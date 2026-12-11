import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mon_budget/app/currency.dart';
import 'package:mon_budget/app/format.dart';
import 'package:mon_budget/app/router.dart';
import 'package:mon_budget/data/app_state.dart';
import 'package:mon_budget/data/catalog.dart';
import 'package:mon_budget/data/models.dart';
import 'package:mon_budget/data/onboarding_prefs.dart';
import 'package:mon_budget/main.dart';
import 'package:mon_budget/screens/historique_screen.dart';
import 'package:mon_budget/screens/ajout_screen.dart';
import 'package:mon_budget/widgets/common.dart';

/// Test amounts are written in FCFA and scaled to the stored [Money] units.
const u = Money.scale;

/// In-memory stand-in for Firestore that records every write (amounts in currency units, as stored).
class FakeStore implements RemoteStore {
  final writes = <String>[];
  RemoteListener? listener;
  var _seq = 0;

  @override
  void start(RemoteListener l) {
    listener = l;
    l.onSettings(null);
  }

  @override
  Future<void> dispose() async {}
  @override
  String newId() => 'fake-${_seq++}';
  @override
  void putTransaction(Transaction t) => writes.add('tx:${t.categoryId}:${Money.toMajor(t.amount)}');
  @override
  void putPlan(String key, MonthPlan plan) => writes.add('plan:$key:${Money.toMajor(plan.global)}');
  @override
  void putGoal(SavingsGoal goal) => writes.add('goal:${goal.name}');
  @override
  void putCategory(Category c, {bool isNew = false}) => writes.add('category:${c.name}:${c.archived ? 'archived' : 'active'}');
  @override
  void contribute(SavingsGoal goal, int amount, Transaction t) => writes.add('contribute:${goal.name}:${Money.toMajor(amount)}');
  @override
  void deleteTransaction(Transaction t, {SavingsGoal? goal}) => writes.add('delete-tx:${t.label}${goal == null ? '' : ':${goal.name}=${Money.toMajor(goal.saved)}'}');
  @override
  void updateGoal(SavingsGoal goal) => writes.add('update-goal:${goal.name}=${Money.toMajor(goal.saved)}');
  @override
  void deleteGoal(SavingsGoal goal) => writes.add('delete-goal:${goal.name}');
  @override
  void putSubcategories(List<Subcategory> subcategories) => writes.add('subcategories:${subcategories.map((x) => '${x.categoryId}/${x.name}${x.archived ? '(archived)' : ''}').join(',')}');
  @override
  void putSettings(Map<String, Object?> settings) => writes.add('settings');
  @override
  Future<void> sync() async {}
}

/// A new (empty) account, with the interface in French.
AppState newAccount(FakeStore store) => AppState.live(auth: null, language: 'fr')..bindAccount(const Account(uid: 'u1', name: 'Awa Koné', email: 'awa@exemple.ci'), store);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final loader = FontLoader('PlusJakartaSans');
    for (final w in [400, 500, 600, 700, 800]) {
      loader.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$w.ttf'));
    }
    await loader.load();
  });

  // AppFormat is global: every test starts in French and FCFA.
  setUp(() {
    AppFormat.lang = 'fr';
    AppFormat.currency = Currencies.xof;
  });

  group('format', () {
    test('FCFA amounts use spaced thousands and a true minus sign', () {
      expect(fmt(351000 * u), '351 000');
      expect(moneySigned(-12500 * u), '−12\u00A0500\u00A0FCFA');
      expect(fmtSigned(650000 * u), '+650\u00A0000');
      expect(moneySigned(0), '0\u00A0FCFA');
      expect(fmtShort(351000 * u), '351\u00A0k');
      expect(fmtShort(1260000 * u), '1,3\u00A0M');
    });

    test('euro and dollar: decimals only when needed, symbol placed per language', () {
      AppFormat.currency = Currencies.eur;
      expect(money(12500), '12,50\u00A0€');
      expect(money(1200 * u), '1\u00A0200\u00A0€');
      expect(moneySigned(-3 * u), '−3\u00A0€');
      AppFormat.lang = 'en';
      expect(money(12500), '€12.50');
      expect(moneySigned(-1234500), '−€1,234.50');
      AppFormat.currency = Currencies.usd;
      expect(money(1200 * u), r'$1,200');
      expect(pct(0.45), '45%');
      AppFormat.currency = Currencies.xof;
      expect(money(12500 * u), '12,500\u00A0FCFA', reason: 'FCFA stays after the number');
    });

    test('typed amounts are parsed to the currency precision', () {
      expect(parseAmount('150 000'), 150000 * u);
      expect(parseAmount('150.000'), 150000 * u, reason: 'grouped thousands in FCFA');
      expect(parseAmount(''), isNull);
      AppFormat.currency = Currencies.eur;
      expect(parseAmount('12,5'), 12500);
      expect(parseAmount('12.50'), 12500);
      expect(parseAmount('12,505'), isNull, reason: 'no thousandths of a euro');
      AppFormat.currency = Currencies.byCode('TND')!;
      expect(parseAmount('2,350'), 2350);
    });

    test('stored amounts round-trip with Firestore units', () {
      expect(Money.toMajor(12500 * u), 12500);
      expect(Money.toMajor(12500), 12.5);
      expect(Money.fromMajor(12.5), 12500);
      expect(Money.fromMajor(0.1 + 0.2), 300);
    });
  });

  group('AppState (demo data)', () {
    test('month totals match the mockups', () {
      final s = AppState.demo();
      expect(s.income, 650000 * u);
      expect(s.expense, 351000 * u);
      expect(s.balance, 299000 * u);
      expect(s.budgetLeft, 99000 * u);
      expect((s.consumption * 100).round(), 78);
      expect(s.daysLeft, 21);
      expect(s.perDay, 4700 * u);
    });

    test('70/90/100 % thresholds flag the 3 categories to watch', () {
      final s = AppState.demo();
      final w = {for (final b in s.watched) b.category.id: b.level};
      expect(w, {'loisirs': BudgetLevel.over, 'comm': BudgetLevel.warn90, 'alim': BudgetLevel.warn70});
    });

    test('adding an expense updates totals and is pending sync until synced', () {
      final s = AppState.demo();
      s.addTransaction(type: TxType.expense, categoryId: 'alim', amount: 5000 * u, date: s.now, hasTime: true);
      expect(s.expense, 356000 * u);
      expect(s.pendingCount, 2);
      s.syncNow();
      expect(s.pendingCount, 0);
    });

    test('CSV export has one line per operation of the month', () {
      final s = AppState.demo();
      final lines = s.transactionsCsv().trim().split('\n');
      expect(lines.first, startsWith('date;'));
      expect(lines.length - 1, s.monthTransactions().length);
    });
  });

  group('AppState (new account)', () {
    test('starts empty, without budget, alerts or report', () {
      final s = newAccount(FakeStore());
      expect(s.displayName, 'Awa');
      expect(s.income, 0);
      expect(s.hasBudget, isFalse);
      expect(s.watched, isEmpty);
      expect(s.lastClosedMonth, isNull);
      expect(s.goals, isEmpty);
      expect(() => [for (final p in StatsPeriod.values) s.stats(p)], returnsNormally);
    });

    test('every change is sent to the remote store', () {
      final store = FakeStore();
      final s = newAccount(store);
      s.saveBudget(global: 300000 * u, caps: {'alim': 100000 * u}, repeat: true);
      s.addTransaction(type: TxType.expense, categoryId: 'alim', amount: 75000 * u, date: s.now, hasTime: true);
      s.addGoal(name: 'Fonds de sécurité', target: 500000 * u, style: 'secu', monthly: 25000 * u);
      s.contribute(s.goals.single, 10000 * u);
      expect(store.writes, containsAllInOrder(['plan:${MonthPlan.key(s.year, s.month)}:300000', 'tx:alim:75000', 'goal:Fonds de sécurité', 'contribute:Fonds de sécurité:10000']));
      expect(s.watched.single.level, BudgetLevel.warn70);
      expect(s.pendingCount, 2);
    });

    test('a budget is carried over to the next months, and past months become archives', () {
      final store = FakeStore();
      final s = newAccount(store);
      final last = DateTime(s.year, s.month - 1, 15);
      store.listener!.onPlans({
        MonthPlan.key(last.year, last.month): const MonthPlan(global: 200000 * u, caps: {'alim': 50000 * u}),
      });
      store.listener!.onTransactions([
        Transaction(id: 'a', label: 'Marché', categoryId: 'alim', amount: 60000 * u, type: TxType.expense, date: last),
        Transaction(id: 'b', label: 'Salaire', categoryId: 'salaire', amount: 400000 * u, type: TxType.income, date: last),
      ], fromServer: true);
      expect(s.globalBudget, 200000 * u);
      final a = s.lastClosedMonth!;
      expect((a.month, a.spent, a.income), (last.month, 60000 * u, 400000 * u));
      expect(a.overCategories, ['alim']);
      expect(s.lastSync, isNotNull);
    });
  });

  group('personal categories', () {
    test('a new category is offered, synced and refuses duplicates', () {
      final store = FakeStore();
      final s = newAccount(store);
      expect(s.categoryNameProblem('transport', TxType.expense), 'Cette catégorie existe déjà.');
      expect(s.categoryNameProblem('  ', TxType.expense), isNotNull);
      final c = s.addCategory(name: ' Tontine ', type: TxType.expense, icon: 'users', color: 'violet')!;
      expect(c.name, 'Tontine');
      expect(s.expenseCategories.map((c) => c.name), containsAllInOrder(['Épargne', 'Tontine', 'Autres dépenses']));
      expect(s.incomeCategories.where((c) => c.custom), isEmpty);
      expect(s.addCategory(name: 'TONTINE', type: TxType.expense, icon: 'gift', color: 'rose'), isNull);
      expect(s.categoryNameProblem('Tontine', TxType.income), isNull, reason: 'same name allowed on the other side');
      expect(store.writes, contains('category:Tontine:active'));
      expect(s.budgets.map((b) => b.category.id), contains(c.id));
    });

    test('archiving hides it from pickers but keeps its history and drops its cap', () {
      final store = FakeStore();
      final s = newAccount(store);
      final c = s.addCategory(name: 'Mariage', type: TxType.expense, icon: 'gift', color: 'rose')!;
      s.saveBudget(global: 100000 * u, caps: {c.id: 20000 * u, 'alim': 50000 * u}, repeat: true);
      s.addTransaction(type: TxType.expense, categoryId: c.id, amount: 15000 * u, date: s.now, hasTime: true);
      s.archiveCategory(c.id);
      expect(s.expenseCategories.map((c) => c.name), isNot(contains('Mariage')));
      expect(s.category(c.id).name, 'Mariage');
      expect(s.caps.containsKey(c.id), isFalse);
      expect(s.caps['alim'], 50000 * u);
      expect(s.budgets.map((b) => b.category.name), contains('Mariage'), reason: 'still spent this month');
      expect(store.writes, containsAllInOrder(['category:Mariage:archived']));
      s.restoreCategory(c.id);
      expect(s.expenseCategories.map((c) => c.name), contains('Mariage'));
    });

    test('renaming keeps the operations and refuses taken names', () {
      final store = FakeStore();
      final s = newAccount(store);
      final c = s.addCategory(name: 'Tontine', type: TxType.expense, icon: 'users', color: 'violet')!;
      s.addCategory(name: 'Scolarité', type: TxType.expense, icon: 'school', color: 'amber');
      s.addTransaction(type: TxType.expense, categoryId: c.id, amount: 10000 * u, date: s.now, hasTime: true);
      expect(s.updateCategory(c.id, name: 'Transport', icon: 'users', color: 'violet'), isNull);
      expect(s.updateCategory(c.id, name: 'scolarité', icon: 'users', color: 'violet'), isNull);
      expect(s.categoryNameProblem('Tontine', TxType.expense, renaming: c.id), isNull, reason: 'its own name');
      final r = s.updateCategory(c.id, name: 'Tontine du quartier', icon: 'money', color: 'teal')!;
      expect((r.id, r.name, r.iconKey, r.colorKey), (c.id, 'Tontine du quartier', 'money', 'teal'));
      expect(s.category(s.allTransactions.first.categoryId).name, 'Tontine du quartier');
      expect(s.spentIn(c.id), 10000 * u);
      expect(store.writes.last, 'category:Tontine du quartier:active');
    });

    test('categories coming from Firestore are merged in', () {
      final store = FakeStore();
      final s = newAccount(store);
      store.listener!.onCategories([Catalog.customCategory(id: 'x', name: 'Loyer perçu', type: TxType.income, icon: 'house', color: 'green')]);
      expect(s.incomeCategories.map((c) => c.name), containsAllInOrder(['Loyer perçu', 'Autres recettes']));
      expect(s.customCategories.single.iconKey, 'house');
    });
  });

  group('screens render on a 390×844 phone without overflow', () {
    Future<void> pump(WidgetTester tester, String route) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      HomeShell.tab.value = 0;
      await tester.pumpWidget(MonBudgetApp(state: AppState.demo(), initialRoute: route));
      await tester.pumpAndSettle();
    }

    for (final route in [Routes.connexion, Routes.ajout, Routes.historique, Routes.notifications, Routes.budgetEdit, Routes.bilan, Routes.export, Routes.profil, Routes.categories]) {
      testWidgets(route, (tester) async {
        await pump(tester, route);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('onboarding: 4 steps, then the sign-up form', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pump(tester, Routes.onboarding);
      expect(find.text('Votre argent, enfin clair'), findsOneWidget);
      for (final title in ['Une dépense, 3 touches', 'Fixez vos limites, on veille', 'Mettez de côté pour vos projets']) {
        await tester.tap(find.text('Suivant'));
        await tester.pumpAndSettle();
        expect(find.text(title), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      expect(find.text('Passer'), findsNothing);
      await tester.tap(find.text('Créer mon compte gratuit'));
      await tester.pumpAndSettle();
      expect(find.text('Votre nom'), findsOneWidget);
      expect(await OnboardingPrefs.seen(), isTrue);
      expect(find.bySemanticsLabel('Retour'), findsNothing, reason: 'no back button on the sign-up form');
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();
      expect(find.text('Continuer avec Google'), findsOneWidget, reason: '« Se connecter » returns to sign-in');
    });

    testWidgets('onboarding: « Passer » opens sign-in', (tester) async {
      SharedPreferences.setMockInitialValues({});
      await pump(tester, Routes.onboarding);
      await tester.tap(find.text('Passer'));
      await tester.pumpAndSettle();
      expect(find.text('Se connecter'), findsWidgets);
      expect(find.text('Votre nom'), findsNothing);
    });

    testWidgets('budget: typing dialog can be cancelled or validated without error', (tester) async {
      await pump(tester, Routes.budgetEdit);
      final amount = find.descendant(of: find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Saisir le budget global'), matching: find.byType(InkWell));
      await tester.tap(amount);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '123');
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(AlertDialog), findsNothing);

      await tester.tap(amount);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '250000');
      await tester.tap(find.text('Valider'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('250\u00A0000'), findsWidgets);
    });

    testWidgets('home flow cards open the add screen on the matching tab', (tester) async {
      Semantics selectedSegment(String label) => tester.widget<Semantics>(
        find.ancestor(of: find.text(label), matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.selected != null)).first,
      );
      await pump(tester, Routes.home);
      for (final (card, tab, other) in [('Revenus', 'Revenu', 'Dépense'), ('Dépenses', 'Dépense', 'Revenu')]) {
        await tester.tap(find.text(card));
        await tester.pumpAndSettle();
        expect(find.byType(AjoutScreen), findsOneWidget);
        expect(selectedSegment(tab).properties.selected, isTrue);
        expect(selectedSegment(other).properties.selected, isFalse);
        tester.state<NavigatorState>(find.byType(Navigator).first).pop();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('a category created from the add screen is selected', (tester) async {
      await pump(tester, Routes.ajout);
      await tester.tap(find.text('Nouvelle'));
      await tester.pumpAndSettle();
      expect(find.text('Nouvelle catégorie'), findsOneWidget);
      await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)), 'Tontine');
      await tester.tap(find.text('Créer la catégorie'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final tile = find.ancestor(of: find.text('Tontine'), matching: find.byWidgetPredicate((w) => w is Semantics && w.properties.selected == true));
      expect(tile, findsOneWidget);
    });

    testWidgets('renaming a category asks for confirmation', (tester) async {
      final s = AppState.demo();
      s.addCategory(name: 'Tontine', type: TxType.expense, icon: 'users', color: 'violet');
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MonBudgetApp(state: s, initialRoute: Routes.categories));
      await tester.pumpAndSettle();
      Future<void> rename(String to) async {
        await tester.tap(find.byTooltip('Renommer Tontine'));
        await tester.pumpAndSettle();
        await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)), to);
        await tester.tap(find.text('Enregistrer'));
        await tester.pumpAndSettle();
        expect(find.text('Renommer la catégorie ?'), findsOneWidget);
      }

      await rename('Tontine famille');
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect(s.customCategories.single.name, 'Tontine', reason: 'cancelled');
      await tester.tapAt(const Offset(195, 60)); // close the sheet
      await tester.pumpAndSettle();

      await rename('Tontine famille');
      await tester.tap(find.text('Renommer'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(s.customCategories.single.name, 'Tontine famille');
      expect(find.text('Tontine famille'), findsWidgets);
      expect(find.byType(BottomSheet), findsNothing);
    });

    testWidgets('profile shows the version line and the copyright', (tester) async {
      await pump(tester, Routes.profil);
      await tester.scrollUntilVisible(find.textContaining('Obité Franck'), 300);
      expect(find.textContaining('© '), findsOneWidget);
      expect(find.textContaining('Développeur mobile Flutter'), findsOneWidget);
      expect(find.textContaining('Mon Budget'), findsWidgets);
    });

    testWidgets('sign-in: fields on the first screen; « Créer un compte » opens sign-up', (tester) async {
      await pump(tester, Routes.connexion);
      expect(find.text('Connexion'), findsOneWidget);
      expect(find.text('Ravi de vous revoir !'), findsOneWidget);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('Mot de passe oublié ?'), findsOneWidget);
      expect(find.text('Continuer avec Google'), findsOneWidget);
      await tester.tap(find.text('Créer un compte'));
      await tester.pumpAndSettle();
      expect(find.text('Créez votre compte'), findsOneWidget);
      expect(find.text('Votre nom'), findsOneWidget);
      await tester.tap(find.text('Se connecter'));
      await tester.pumpAndSettle();
      expect(find.text('Votre nom'), findsNothing, reason: 'back to the sign-in screen');
      expect(find.text('Continuer avec Google'), findsOneWidget);
      await tester.tap(find.text('Se connecter').last);
      await tester.pumpAndSettle();
      expect(find.text('Renseignez votre e-mail et votre mot de passe.'), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), 'awa@exemple.ci');
      await tester.enterText(find.byType(TextField).at(1), 'secret1');
      await tester.tap(find.text('Se connecter').last);
      await tester.pumpAndSettle();
      expect(find.text('Dernières opérations'), findsOneWidget, reason: 'demo mode opens the app');
      expect(tester.takeException(), isNull);
    });

    testWidgets('new operation: the amount stays in sight while the keypad scrolls', (tester) async {
      tester.view.physicalSize = const Size(360 * 3, 640 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MonBudgetApp(state: AppState.demo(), initialRoute: Routes.ajout));
      await tester.pumpAndSettle();
      final amount = find.byType(Amount).first;
      final top = tester.getTopLeft(amount);
      await tester.drag(find.byKey(const Key('ajout-scroll')), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(amount), top);
      await tester.tap(find.text('7'));
      await tester.pumpAndSettle();
      expect(find.textContaining('7'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    testWidgets('home tabs', (tester) async {
      await pump(tester, Routes.home);
      expect(find.text('Dernières opérations'), findsOneWidget);
      for (final (i, title) in [(1, 'Budgets'), (2, 'Épargne'), (3, 'Statistiques')]) {
        HomeShell.tab.value = i;
        await tester.pumpAndSettle();
        expect(find.text(title), findsWidgets);
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('new account: every screen handles empty data', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      for (final route in [Routes.home, Routes.historique, Routes.notifications, Routes.budgetEdit, Routes.bilan, Routes.export, Routes.profil, Routes.categories]) {
        HomeShell.tab.value = 0;
        await tester.pumpWidget(MonBudgetApp(key: ValueKey(route), state: newAccount(FakeStore()), initialRoute: route));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: route);
        if (route == Routes.home) {
          expect(find.text('Aucun budget défini'), findsOneWidget);
          for (final i in [1, 2, 3]) {
            HomeShell.tab.value = i;
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: 'tab $i');
          }
        }
        if (route == Routes.bilan) expect(find.text('Pas encore de bilan'), findsOneWidget);
      }
    });

    testWidgets('a savings goal can be created from the empty state', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final s = newAccount(FakeStore());
      HomeShell.tab.value = 2;
      await tester.pumpWidget(MonBudgetApp(state: s, initialRoute: Routes.home));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Créer un objectif').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Rentrée scolaire');
      await tester.enterText(find.byType(TextField).at(1), '500 000');
      await tester.tap(find.text('Créer l’objectif'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(s.goals.single.target, 500000 * u);
      expect(find.text('Rentrée scolaire'), findsOneWidget);
    });

    testWidgets('saving an expense from the keypad returns home', (tester) async {
      await pump(tester, Routes.home);
      await tester.tap(find.bySemanticsLabel('Ajouter une opération'));
      await tester.pumpAndSettle();
      await tapKeys(tester, ['5', '000']);
      await tester.ensureVisible(find.text('Enregistrer la dépense'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer la dépense'));
      await tester.pumpAndSettle();
      expect(find.text('Dernières opérations'), findsOneWidget);
      expect(find.textContaining('5\u00A0000\u00A0FCFA'), findsWidgets);
    });
  });

  group('universal: currency and language', () {
    Future<AppState> pumpState(WidgetTester tester, AppState s, String route) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      HomeShell.tab.value = 0;
      await tester.pumpWidget(MonBudgetApp(key: ValueKey(route), state: s, initialRoute: route));
      await tester.pumpAndSettle();
      return s;
    }

    testWidgets('every screen renders in English with dollars, without overflow', (tester) async {
      for (final route in [Routes.onboarding, Routes.connexion, Routes.connexionEmail, Routes.home, Routes.ajout, Routes.historique, Routes.notifications, Routes.budgetEdit, Routes.bilan, Routes.export, Routes.profil, Routes.categories]) {
        final s = AppState.demo()
          ..setLanguage('en')
          ..setCurrency(Currencies.usd);
        await pumpState(tester, s, route);
        expect(tester.takeException(), isNull, reason: route);
        if (route == Routes.home) {
          expect(find.text('Latest transactions'), findsOneWidget);
          expect(find.text('Home'), findsOneWidget);
          expect(find.textContaining(r'$12,500'), findsWidgets);
          for (final i in [1, 2, 3]) {
            HomeShell.tab.value = i;
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: 'tab $i');
          }
          for (final p in ['Week', 'Year']) {
            await tester.tap(find.text(p));
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: p);
          }
        }
      }
    });

    testWidgets('profile: the language can be switched to English and back', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final s = await pumpState(tester, AppState.demo(), Routes.profil);
      await tester.tap(find.text('Langue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(s.language, 'en');
      expect(find.text('Profile & settings'), findsOneWidget);
      expect(find.text('Food & groceries'), findsNothing);
      await tester.tap(find.text('Language'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Français'));
      await tester.pumpAndSettle();
      expect(find.text('Profil & paramètres'), findsOneWidget);
      expect((await SharedPreferences.getInstance()).getString('language'), 'fr');
    });

    testWidgets('profile: switching to euro warns that amounts are not converted', (tester) async {
      final s = await pumpState(tester, AppState.demo(), Routes.profil);
      await tester.tap(find.text('Devise'));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField)), 'eur');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Euro'));
      await tester.pumpAndSettle();
      expect(find.text('Passer en Euro ?'), findsOneWidget);
      expect(find.textContaining('12\u00A0500\u00A0FCFA deviendra 12\u00A0500\u00A0€'), findsOneWidget);
      await tester.tap(find.text('Changer'));
      await tester.pumpAndSettle();
      expect(s.currency, Currencies.eur);
      expect(s.income, 650000 * u, reason: 'no conversion');
      expect(find.textContaining('Euro (€ · EUR)'), findsOneWidget);
    });

    testWidgets('keypad: decimal point for the euro, saved to the cent', (tester) async {
      final s = AppState.demo()..setCurrency(Currencies.eur);
      await pumpState(tester, s, Routes.ajout);
      expect(find.bySemanticsLabel('Trois zéros'), findsNothing);
      await tapKeys(tester, ['1', '2', ',', '5', '0', '9']);
      expect(find.textContaining('12,50'), findsWidgets, reason: 'third decimal ignored');
      final before = s.expense;
      await tester.ensureVisible(find.text('Enregistrer la dépense'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Enregistrer la dépense'));
      await tester.pumpAndSettle();
      expect(s.expense - before, 12500);
    });

    testWidgets('a new account takes the currency of the phone’s country; FCFA data stays FCFA', (tester) async {
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      tester.platformDispatcher.localesTestValue = const [Locale('fr', 'SN')];
      expect(newAccount(FakeStore()).currency, Currencies.xof);
      tester.platformDispatcher.localesTestValue = const [Locale('fr', 'FR')];
      final store = FakeStore();
      final s = newAccount(store);
      expect(s.currency, Currencies.eur);
      expect(s.currencyChosen, isFalse);
      s.addTransaction(type: TxType.expense, categoryId: 'alim', amount: 12500, date: s.now, hasTime: true);
      expect(s.currencyChosen, isTrue, reason: 'pinned at the first operation');
      expect(store.writes, containsAllInOrder(['settings', 'tx:alim:12.5']));

      final old = newAccount(FakeStore());
      old.onTransactions([Transaction(id: 'a', label: 'Marché', categoryId: 'alim', amount: 5000 * u, type: TxType.expense, date: old.now)], fromServer: true);
      expect(old.currency, Currencies.xof, reason: 'accounts from before currencies hold FCFA');
      old.onSettings({'currency': 'GNF'});
      expect(old.currency.code, 'GNF');
    });
  });

  group('savings goals: undo, withdraw, edit, delete', () {
    test('a deposit is linked to its goal; deleting it gives the amount back', () {
      final store = FakeStore();
      final s = newAccount(store);
      s.addGoal(name: 'Fonds de sécurité', target: 360000 * u, style: 'secu', monthly: 30000 * u);
      final g = s.goals.single;
      final first = s.contribute(g, 25000 * u);
      s.contribute(g, 10000 * u);
      expect((g.saved, s.expense), (35000 * u, 35000 * u));
      expect(s.goalOf(first), g);
      s.deleteTransaction(first.id);
      expect((g.saved, s.expense), (10000 * u, 10000 * u));
      expect(store.writes.last, 'delete-tx:Versement · Fonds de sécurité:Fonds de sécurité=10000');
    });

    test('deposits made before the link are recognised by their label', () {
      final store = FakeStore();
      final s = newAccount(store);
      s.addGoal(name: 'Fond de Sécurité', target: 360000 * u, style: 'secu');
      s.goals.single.saved = 35000 * u;
      store.listener!.onTransactions([
        Transaction(id: 'old', label: 'Versement · Fond de Sécurité', categoryId: 'epargne', amount: 25000 * u, type: TxType.expense, date: s.now),
        Transaction(id: 'other', label: 'Tontine', categoryId: 'epargne', amount: 5000 * u, type: TxType.expense, date: s.now),
      ], fromServer: true);
      expect(s.goalOf(s.allTransactions.firstWhere((t) => t.id == 'other')), isNull);
      s.deleteTransaction('old');
      expect(s.goals.single.saved, 10000 * u);
    });

    test('withdraw, edit and delete keep the history consistent', () {
      final store = FakeStore();
      final s = newAccount(store);
      s.addGoal(name: 'PC', target: 500000 * u, style: 'pc', monthly: 20000 * u);
      final g = s.goals.single;
      s.contribute(g, 50000 * u);
      s.withdraw(g, 70000 * u);
      expect(g.saved, 0, reason: 'never below zero');
      expect(s.expense, 50000 * u, reason: 'a withdrawal records no operation');
      s.contribute(g, 30000 * u);
      s.updateGoal(g.id, name: 'Ordinateur', target: 600000 * u, style: 'pc', deadline: DateTime(s.year + 1, s.month));
      final e = s.goals.single;
      expect((e.name, e.target, e.saved, e.monthly), ('Ordinateur', 600000 * u, 30000 * u, null));
      s.deleteGoal(e.id);
      expect(s.goals, isEmpty);
      expect(s.allTransactions.length, 2, reason: 'deposits stay in the history');
      expect(store.writes, containsAllInOrder(['update-goal:PC=0', 'update-goal:Ordinateur=30000', 'delete-goal:Ordinateur']));
    });

    Future<AppState> pumpSavings(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final s = AppState.demo();
      HomeShell.tab.value = 2;
      await tester.pumpWidget(MonBudgetApp(state: s, initialRoute: Routes.home));
      await tester.pumpAndSettle();
      return s;
    }

    testWidgets('« + 10 000 » can be undone from the message', (tester) async {
      final s = await pumpSavings(tester);
      final g = s.goals.first;
      final before = (g.saved, s.expense);
      final add = find.descendant(of: find.ancestor(of: find.text(g.name), matching: find.byType(AppCard)), matching: find.byType(OutlinedButton));
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(g.saved, before.$1 + 10000 * u);
      await tester.tap(find.text('Annuler'));
      await tester.pumpAndSettle();
      expect((g.saved, s.expense), before);
      expect(find.text('Versement annulé'), findsOneWidget);
    });

    testWidgets('the suggested deposit asks for confirmation first', (tester) async {
      final s = await pumpSavings(tester);
      final tip = find.textContaining('Épargner 25');
      if (tip.evaluate().isEmpty) return; // no tip with this dataset
      final before = s.totalSaved;
      await tester.tap(tip);
      await tester.pumpAndSettle();
      expect(find.textContaining('Verser 25'), findsOneWidget);
      await tester.tap(find.text('Annuler').last);
      await tester.pumpAndSettle();
      expect(s.totalSaved, before);
    });

    testWidgets('tapping a goal: withdraw, edit and delete', (tester) async {
      final s = await pumpSavings(tester);
      final g = s.goals.first;
      final saved = g.saved;
      await tester.ensureVisible(find.text(g.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text(g.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retirer un montant'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '5 000');
      await tester.tap(find.text('Retirer'));
      await tester.pumpAndSettle();
      expect(s.goals.first.saved, saved - 5000 * u);

      await tester.ensureVisible(find.text(g.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text(g.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modifier l’objectif'));
      await tester.pumpAndSettle();
      expect(find.text('Modifier l’objectif'), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(0), 'Fonds de secours');
      await tester.tap(find.text('Enregistrer'));
      await tester.pumpAndSettle();
      expect(s.goals.first.name, 'Fonds de secours');
      expect(s.goals.first.saved, saved - 5000 * u);

      await tester.ensureVisible(find.text('Fonds de secours'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fonds de secours'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer l’objectif'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(s.goals.map((x) => x.name), isNot(contains('Fonds de secours')));
      expect(tester.takeException(), isNull);
    });

    testWidgets('an operation can be deleted from the history, after confirmation', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final s = AppState.demo();
      await tester.pumpWidget(MonBudgetApp(state: s, initialRoute: Routes.historique));
      await tester.pumpAndSettle();
      final count = s.allTransactions.length;
      final expense = s.expense;
      await tester.tap(find.text('Taxi compteur'));
      await tester.pumpAndSettle();
      expect(find.text('Détail de l’opération'), findsOneWidget);
      await tester.tap(find.text('Supprimer l’opération'));
      await tester.pumpAndSettle();
      expect(find.text('Supprimer cette opération ?'), findsOneWidget);
      await tester.tap(find.text('Supprimer'));
      await tester.pumpAndSettle();
      expect(s.allTransactions.length, count - 1);
      expect(s.expense, expense - 3000 * u);
      expect(find.text('Opération supprimée'), findsOneWidget);
    });
  });

  group('correcting an operation', () {
    test('updateTransaction keeps the id and moves the amount to the new category', () {
      final store = FakeStore();
      final s = newAccount(store);
      s.addTransaction(type: TxType.expense, categoryId: 'alim', amount: 4000 * u, date: s.now, hasTime: true);
      final t = s.allTransactions.single;
      s.updateTransaction(t.id, type: TxType.expense, categoryId: 'transport', amount: 4500 * u, date: t.date, hasTime: true);
      final e = s.allTransactions.single;
      expect((e.id, e.categoryId, e.amount, e.label), (t.id, 'transport', 4500 * u, s.category('transport').name));
      expect(s.budgets.firstWhere((b) => b.category.id == 'alim').spent, 0);
      expect(s.budgets.firstWhere((b) => b.category.id == 'transport').spent, 4500 * u);
    });

    testWidgets('from the history: details → Modifier → another category', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final s = AppState.demo();
      await tester.pumpWidget(MonBudgetApp(state: s, initialRoute: Routes.historique));
      await tester.pumpAndSettle();
      final t = s.allTransactions.firstWhere((t) => t.label == 'Taxi compteur');
      final count = s.allTransactions.length;
      await tester.tap(find.text('Taxi compteur'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Modifier l’opération'));
      await tester.pumpAndSettle();
      expect(find.text('Modifier l’opération'), findsOneWidget, reason: 'title of the form');
      final other = s.expenseCategories.firstWhere((c) => c.id != t.categoryId);
      await tester.tap(find.text(other.shortLabel).first);
      await tester.pumpAndSettle();
      final save = find.text('Enregistrer les modifications');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      final e = s.allTransactions.firstWhere((x) => x.id == t.id);
      expect((e.categoryId, e.amount, e.date, e.label, s.allTransactions.length), (other.id, t.amount, t.date, 'Taxi compteur', count));
      expect(find.text('Opération modifiée'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('savings line of the budget', () {
    test('reaching or passing the Épargne amount is good news, never an alert', () {
      final store = FakeStore();
      final s = newAccount(store);
      s.saveBudget(global: 200000 * u, caps: {'epargne': 30000 * u, 'loisirs': 10000 * u}, repeat: false);
      s.addTransaction(type: TxType.expense, categoryId: 'epargne', amount: 30000 * u, date: s.now, hasTime: true);
      final saving = s.budgets.firstWhere((b) => b.category.id == 'epargne');
      expect(saving.level, BudgetLevel.savingDone);
      expect(s.watched, isEmpty);
      s.addTransaction(type: TxType.expense, categoryId: 'epargne', amount: 5000 * u, date: s.now, hasTime: true);
      expect(s.watched, isEmpty, reason: 'saving more than planned is not "over"');
      s.addTransaction(type: TxType.expense, categoryId: 'loisirs', amount: 12000 * u, date: s.now, hasTime: true);
      expect(s.watched.map((b) => b.category.id), ['loisirs'], reason: 'other categories still warn');
    });

    test('a closed month does not count extra savings as a missed budget', () {
      final a = ArchivedMonth(year: 2026, month: 10, incomeByCategory: const {}, spentByCategory: {'epargne': 40000 * u, 'loisirs': 5000 * u}, caps: {'epargne': 30000 * u, 'loisirs': 10000 * u});
      expect(a.overCategories, isEmpty);
      expect(a.respectedCount, 2);
    });

    testWidgets('budgets screen: savings reached is shown in green, not in « À surveiller »', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final s = AppState.demo();
      s.saveBudget(global: s.globalBudget, caps: {...s.caps, 'epargne': 25000 * u}, repeat: false);
      HomeShell.tab.value = 1;
      await tester.pumpWidget(MonBudgetApp(state: s, initialRoute: Routes.home));
      await tester.pumpAndSettle();
      expect(find.textContaining('Objectif d’épargne atteint'), findsOneWidget);
      expect(s.watched.any((b) => b.category.isSaving), isFalse);
    });
  });

  group('new operation: optional savings goal', () {
    test('a savings expense sent to a goal also fills the goal; without one it does not', () {
      final store = FakeStore();
      final s = newAccount(store);
      s.addGoal(name: 'Fonds de sécurité', target: 360000 * u, style: 'secu');
      final g = s.goals.single;
      s.addTransaction(type: TxType.expense, categoryId: 'epargne', amount: 30000 * u, date: s.now, hasTime: true, goalId: g.id);
      expect(g.saved, 30000 * u);
      final t = s.allTransactions.single;
      expect((t.goalId, t.label, s.goalOf(t)), (g.id, 'Versement · Fonds de sécurité', g));
      expect(store.writes.last, 'contribute:Fonds de sécurité:30000');
      s.addTransaction(type: TxType.expense, categoryId: 'epargne', amount: 10000 * u, date: s.now, hasTime: true);
      expect(g.saved, 30000 * u, reason: 'free saving, no goal');
      s.addTransaction(type: TxType.expense, categoryId: 'alim', amount: 2000 * u, date: s.now, hasTime: true, goalId: g.id);
      expect(g.saved, 30000 * u, reason: 'only savings expenses go to a goal');
    });

    Future<AppState> openAjout(WidgetTester tester, AppState s) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MonBudgetApp(state: s, initialRoute: Routes.home));
      await tester.pumpAndSettle();
      tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(Routes.ajout);
      await tester.pumpAndSettle();
      return s;
    }

    Future<void> typeAmount(WidgetTester tester, List<String> keys) async {
      for (final k in keys) {
        final key = find.descendant(of: find.byKey(const Key('ajout-scroll')), matching: find.text(k)).last;
        await tester.ensureVisible(key);
        await tester.tap(key);
        await tester.pump();
      }
    }

    testWidgets('the choice only shows for Épargne, « Aucun » by default, then a goal', (tester) async {
      final s = await openAjout(tester, AppState.demo());
      expect(find.textContaining('Objectif d’épargne', findRichText: true), findsNothing);
      await tester.tap(find.text('Épargne'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Objectif d’épargne', findRichText: true), findsOneWidget);
      final g = s.goals.first;
      final saved = g.saved;
      await tester.tap(find.text(g.name));
      await tester.pumpAndSettle();
      await typeAmount(tester, ['5', '000']);
      final save = find.text('Enregistrer la dépense');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(g.saved, saved + 5000 * u);
      expect(find.textContaining('versés sur « ${g.name} »'), findsOneWidget);
    });

    testWidgets('no goal yet: one can be created from the form, then it is selected', (tester) async {
      final s = await openAjout(tester, newAccount(FakeStore()));
      await tester.tap(find.text('Épargne'));
      await tester.pumpAndSettle();
      expect(find.textContaining('pas encore d’objectif'), findsOneWidget);
      await tester.tap(find.text('Nouvel objectif'));
      await tester.pumpAndSettle();
      final sheetFields = find.descendant(of: find.byType(BottomSheet), matching: find.byType(TextField));
      await tester.enterText(sheetFields.at(0), 'Fonds de sécurité');
      await tester.enterText(sheetFields.at(1), '360 000');
      await tester.tap(find.text('Créer l’objectif'));
      await tester.pumpAndSettle();
      final g = s.goals.single;
      await typeAmount(tester, ['3', '0', '0', '0', '0']);
      final save = find.text('Enregistrer la dépense');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(g.saved, 30000 * u, reason: 'the new goal was selected');
      expect(tester.takeException(), isNull);
    });
  });

  group('budget lines: tap to add, long press for the history', () {
    Future<AppState> openBudgets(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final s = AppState.demo();
      HomeShell.tab.value = 1;
      await tester.pumpWidget(MonBudgetApp(state: s, initialRoute: Routes.home));
      await tester.pumpAndSettle();
      return s;
    }

    testWidgets('tap: « Nouvelle opération » opens on that category', (tester) async {
      final s = await openBudgets(tester);
      await tester.tap(find.text('Communication & Internet'));
      await tester.pumpAndSettle();
      expect(find.text('Nouvelle opération'), findsOneWidget);
      final before = {for (final t in s.allTransactions) t.id};
      for (final k in ['2', '000']) {
        final key = find.descendant(of: find.byKey(const Key('ajout-scroll')), matching: find.text(k)).last;
        await tester.ensureVisible(key);
        await tester.tap(key);
        await tester.pump();
      }
      final save = find.text('Enregistrer la dépense');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final added = s.allTransactions.where((t) => !before.contains(t.id)).single;
      expect((added.categoryId, added.amount), ('comm', 2000 * u));
    });

    testWidgets('long press: the operations of that category only', (tester) async {
      final s = await openBudgets(tester);
      await tester.longPress(find.text('Loisirs'));
      await tester.pumpAndSettle();
      expect(find.text('Historique'), findsOneWidget);
      final loisirs = s.monthTransactions().where((t) => t.categoryId == 'loisirs').toList();
      final other = s.monthTransactions().firstWhere((t) => t.categoryId != 'loisirs');
      expect(loisirs, isNotEmpty);
      expect(find.text(loisirs.first.label), findsOneWidget);
      expect(find.text(other.label), findsNothing);
    });

    testWidgets('past month: no « + » and a tap opens nothing', (tester) async {
      await openBudgets(tester);
      await tester.tap(find.bySemanticsLabel('Mois précédent'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Loisirs'));
      await tester.pumpAndSettle();
      expect(find.text('Nouvelle opération'), findsNothing);
      await tester.longPress(find.text('Loisirs'));
      await tester.pumpAndSettle();
      expect(find.text('Historique'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('colour of the phone navigation bar', () {
    testWidgets('white, with no line, on every screen', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      tester.view.viewPadding = const FakeViewPadding(bottom: 48 * 3);
      tester.view.padding = const FakeViewPadding(bottom: 48 * 3);
      addTearDown(tester.view.reset);
      HomeShell.tab.value = 0;
      for (final route in [Routes.onboarding, Routes.connexion, Routes.home, Routes.ajout]) {
        await tester.pumpWidget(MonBudgetApp(key: ValueKey(route), state: AppState.demo(), initialRoute: route));
        await tester.pumpAndSettle();
        final strip = tester.widget<ColoredBox>(find.byKey(const Key('system-nav-strip')));
        expect(strip.color, Colors.white, reason: route);
        expect(tester.getSize(find.byKey(const Key('system-nav-strip'))).height, 48, reason: route);
      }
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('fixed headers', () {
    Future<void> open(WidgetTester tester, String route, {int tab = 0, Size size = const Size(390, 844)}) async {
      tester.view.physicalSize = size * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      HomeShell.tab.value = tab;
      await tester.pumpWidget(MonBudgetApp(key: UniqueKey(), state: AppState.demo(), initialRoute: route));
      await tester.pumpAndSettle();
    }

    Future<void> staysPut(WidgetTester tester, Finder fixed, Finder scrolled, {bool scrolls = true}) async {
      final before = tester.getTopLeft(fixed);
      final moving = tester.getTopLeft(scrolled);
      await tester.drag(scrolled, const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(fixed), before, reason: 'header stays in place');
      if (scrolls) expect(tester.getTopLeft(scrolled).dy, lessThan(moving.dy), reason: 'content scrolls');
    }

    testWidgets('home: name and « Budget restant » stay, the rest scrolls', (tester) async {
      await open(tester, Routes.home);
      await staysPut(tester, find.textContaining('Budget restant'), find.text('Dernières opérations'));
    });

    testWidgets('budgets: summary and filters stay, the categories scroll', (tester) async {
      await open(tester, Routes.home, tab: 1);
      await staysPut(tester, find.text('Dans les clous'), find.text('Alimentation'));
    });

    testWidgets('savings, stats, history, alerts, profile, categories', (tester) async {
      await open(tester, Routes.home, tab: 2);
      await staysPut(tester, find.text('Total épargné'), find.text('Mes objectifs'));
      await open(tester, Routes.home, tab: 3);
      await staysPut(tester, find.text('Semaine'), find.byType(AppCard).first);
      await open(tester, Routes.historique);
      await staysPut(tester, find.text('Revenus').first, find.text('Marché de Cocody'));
      await open(tester, Routes.notifications);
      await staysPut(tester, find.text('Rappel quotidien'), find.byType(AppCard).at(1));
      await open(tester, Routes.profil);
      await staysPut(tester, find.text('Modifier'), find.text('Préférences'));
      await open(tester, Routes.categories);
      await staysPut(tester, find.textContaining('tontine'), find.text('Sous-catégories'), scrolls: false);
    });

    testWidgets('small phone: the header scrolls away, nothing overflows', (tester) async {
      for (final (route, tab) in [(Routes.home, 0), (Routes.home, 1), (Routes.home, 2), (Routes.home, 3), (Routes.historique, 0), (Routes.notifications, 0), (Routes.profil, 0), (Routes.categories, 0)]) {
        await open(tester, route, tab: tab, size: const Size(360, 600));
        expect(tester.takeException(), isNull, reason: '$route $tab');
      }
    });
  });

  group('subcategories', () {
    test('create, validate, rename, archive; operations keep them', () {
      final store = FakeStore();
      final s = newAccount(store);
      expect(s.addSubcategory('transport', '  '), isNull);
      final work = s.addSubcategory('transport', 'Travail')!;
      expect(s.addSubcategory('transport', 'travail'), isNull, reason: 'same name, any case');
      expect(s.addSubcategory('alim', 'Travail'), isNotNull, reason: 'same name in another category is fine');
      expect(store.writes.last, startsWith('subcategories:transport/Travail'));
      s.addTransaction(type: TxType.expense, categoryId: 'transport', amount: 3000 * u, date: s.now, hasTime: true, subcategoryId: work.id);
      s.addTransaction(type: TxType.expense, categoryId: 'alim', amount: 2000 * u, date: s.now, hasTime: true, subcategoryId: work.id);
      final txs = s.allTransactions;
      expect(txs.firstWhere((t) => t.categoryId == 'transport').subcategoryId, work.id);
      expect(txs.firstWhere((t) => t.categoryId == 'alim').subcategoryId, isNull, reason: 'a subcategory of another category is ignored');
      expect(s.renameSubcategory(work.id, 'Boulot')!.name, 'Boulot');
      s.archiveSubcategory(work.id);
      expect(s.subcategoriesOf('transport'), isEmpty);
      expect(s.subcategory(work.id)!.archived, isTrue, reason: 'kept for the history');
      s.restoreSubcategory(work.id);
      expect(s.subcategoriesOf('transport').single.name, 'Boulot');
      for (var i = 0; i < AppState.maxSubcategories - 1; i++) {
        s.addSubcategory('transport', 'S$i');
      }
      expect(s.addSubcategory('transport', 'Une de trop'), isNull, reason: 'limit per category');
    });

    test('the split of a category, largest first, then « sans sous-catégorie »', () {
      final s = AppState.demo();
      final transport = s.monthTransactions().where((t) => t.categoryId == 'transport');
      final split = s.subcategorySplit(transport);
      expect([for (final (x, a) in split) (x?.name, a)], [(null, 6000 * u), ('Église', 5500 * u), ('Travail', 4500 * u)]);
    });

    Future<AppState> pumpAt(WidgetTester tester, String route, {Object? arguments}) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      HomeShell.tab.value = 0;
      final s = AppState.demo();
      await tester.pumpWidget(MonBudgetApp(state: s, initialRoute: Routes.home));
      await tester.pumpAndSettle();
      tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(route, arguments: arguments);
      await tester.pumpAndSettle();
      return s;
    }

    Future<void> save(WidgetTester tester) async {
      final b = find.text('Enregistrer la dépense');
      await tester.ensureVisible(b);
      await tester.pumpAndSettle();
      await tester.tap(b);
      await tester.pumpAndSettle();
    }

    testWidgets('new operation: pick a subcategory, or create one on the fly', (tester) async {
      final s = await pumpAt(tester, Routes.ajout);
      expect(find.text('Ajouter une sous-catégorie (facultatif)'), findsOneWidget, reason: 'Alimentation has none yet');
      await tester.tap(find.text('Transport'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Sous-catégorie', findRichText: true), findsWidgets);
      await tester.tap(find.text('Église'));
      await tester.pumpAndSettle();
      final before = {for (final t in s.allTransactions) t.id};
      await tapKeys(tester, ['2', '000']);
      await save(tester);
      final added = s.allTransactions.where((t) => !before.contains(t.id)).single;
      expect((added.categoryId, s.subcategory(added.subcategoryId)?.name), ('transport', 'Église'));

      tester.state<NavigatorState>(find.byType(Navigator)).pushNamed(Routes.ajout);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ajouter une sous-catégorie (facultatif)'));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), 'Cantine');
      await tester.tap(find.text('Ajouter'));
      await tester.pumpAndSettle();
      final ids = {for (final t in s.allTransactions) t.id};
      await tapKeys(tester, ['3', '000']);
      await save(tester);
      final second = s.allTransactions.where((t) => !ids.contains(t.id)).single;
      expect((second.categoryId, s.subcategory(second.subcategoryId)?.name), ('alim', 'Cantine'), reason: 'the new subcategory was selected');
      expect(find.textContaining('Alimentation · Cantine'), findsOneWidget, reason: 'shown on the home list');
    });

    testWidgets('history of a category: breakdown and subcategory filter', (tester) async {
      await pumpAt(tester, Routes.historique, arguments: const HistoryFilter(categoryId: 'transport'));
      expect(find.text('Répartition · Transport'), findsOneWidget);
      expect(find.text('Taxi compteur'), findsOneWidget);
      await tester.tap(find.widgetWithText(PillChip, 'Église'));
      await tester.pumpAndSettle();
      expect(find.text('Taxi'), findsOneWidget);
      expect(find.text('Taxi compteur'), findsNothing);
      await tester.tap(find.widgetWithText(PillChip, 'Sans sous-catégorie'));
      await tester.pumpAndSettle();
      expect(find.text('Carburant'), findsOneWidget);
      expect(find.text('Taxi'), findsNothing);
    });

    testWidgets('« Mes catégories »: tap a category to add a subcategory', (tester) async {
      final s = await pumpAt(tester, Routes.categories);
      final transport = find.text('Travail · Église');
      await tester.ensureVisible(transport);
      await tester.pumpAndSettle();
      await tester.tap(transport);
      await tester.pumpAndSettle();
      expect(find.text('Sous-catégories · Transport'), findsOneWidget);
      await tester.tap(find.text('Ajouter une sous-catégorie'));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)), 'Cours de violon');
      await tester.tap(find.text('Ajouter'));
      await tester.pumpAndSettle();
      expect(s.subcategoriesOf('transport').map((x) => x.name), ['Travail', 'Église', 'Cours de violon']);
      expect(tester.takeException(), isNull);
    });

    testWidgets('editing an operation keeps its subcategory and can change it', (tester) async {
      final s = await pumpAt(tester, Routes.historique);
      final t = s.allTransactions.firstWhere((t) => t.label == 'Taxi compteur');
      await tester.tap(find.text('Taxi compteur'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Transport · Travail'), findsWidgets);
      await tester.tap(find.text('Modifier l’opération'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PillChip, 'Église'));
      await tester.pumpAndSettle();
      final b = find.text('Enregistrer les modifications');
      await tester.ensureVisible(b);
      await tester.pumpAndSettle();
      await tester.tap(b);
      await tester.pumpAndSettle();
      expect(s.subcategory(s.allTransactions.firstWhere((x) => x.id == t.id).subcategoryId)?.name, 'Église');
    });

    test('CSV: a subcategory column, and the split in the statistics export', () {
      final s = AppState.demo();
      final lines = s.transactionsCsv().trim().split('\n');
      expect(lines.first.split(';'), ['date', 'heure', 'type', 'categorie', 'sous_categorie', 'libelle', 'montant_${s.currency.code.toLowerCase()}', 'note']);
      final taxi = lines.firstWhere((x) => x.contains(';Taxi compteur;')).split(';');
      expect(taxi[3], 'Transport');
      expect(taxi[4], 'Travail');
      expect(lines.firstWhere((x) => x.contains(';Carburant;')).split(';')[4], '', reason: 'no subcategory');
      expect(lines.skip(1).every((x) => x.split(';').length == 8), isTrue);
      final stats = s.statsCsv();
      expect(stats, contains('part_Transport_Église;34%'));
      expect(stats, contains('part_Transport_Sans sous-catégorie;38%'));
    });

    test('statistics: split of a category over each period', () {
      final s = AppState.demo();
      final month = s.statsSubcategorySplit(StatsPeriod.month, 'transport');
      expect([for (final (x, a) in month) (x?.name, a)], [(null, 6000 * u), ('Église', 5500 * u), ('Travail', 4500 * u)]);
      expect(s.stats(StatsPeriod.month).slices.first.categoryId, 'logement');
      expect([for (final (c, a) in s.statsSubcategorized(StatsPeriod.month)) (c.id, a)], [('transport', 16000 * u)], reason: 'even outside the top 4 of the donut');
      for (final p in StatsPeriod.values) {
        expect(s.statsSubcategorySplit(p, 'transport').fold(0, (a, e) => a + e.$2), greaterThanOrEqualTo(p == StatsPeriod.week ? 0 : 16000 * u));
      }
    });

    testWidgets('statistics: tapping Transport shows its subcategories', (tester) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      HomeShell.tab.value = 3;
      await tester.pumpWidget(MonBudgetApp(state: AppState.demo(), initialRoute: Routes.home));
      await tester.pumpAndSettle();
      expect(find.text('Détail par sous-catégorie'), findsOneWidget);
      expect(find.text('2 sous-catégories'), findsOneWidget);
      final slice = find.byKey(const Key('sub-split-transport'));
      await tester.ensureVisible(slice);
      await tester.pumpAndSettle();
      await tester.tap(slice);
      await tester.pumpAndSettle();
      expect(find.text('Répartition · Transport'), findsOneWidget);
      expect(find.text('Église'), findsOneWidget);
      expect(find.text('Travail'), findsOneWidget);
      expect(find.text('Sans sous-catégorie'), findsOneWidget);
      expect(find.byKey(const Key('sub-split-alim')), findsNothing, reason: 'no subcategory, nothing to open');
      expect(tester.takeException(), isNull);
      HomeShell.tab.value = 0;
    });
  });
}
/// Taps keys of the « Nouvelle opération » keypad, scrolling to each first.
Future<void> tapKeys(WidgetTester tester, List<String> keys) async {
  for (final k in keys) {
    final key = find.descendant(of: find.byKey(const Key('ajout-scroll')), matching: find.text(k)).last;
    await tester.ensureVisible(key);
    await tester.pumpAndSettle();
    await tester.tap(key);
    await tester.pump();
  }
}
