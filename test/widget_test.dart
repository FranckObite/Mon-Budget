import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mon_budget/app/format.dart';
import 'package:mon_budget/app/router.dart';
import 'package:mon_budget/data/app_state.dart';
import 'package:mon_budget/data/models.dart';
import 'package:mon_budget/data/onboarding_prefs.dart';
import 'package:mon_budget/main.dart';

/// In-memory stand-in for Firestore that records every write.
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
  void putTransaction(Transaction t) => writes.add('tx:${t.categoryId}:${t.amount}');
  @override
  void putPlan(String key, MonthPlan plan) => writes.add('plan:$key:${plan.global}');
  @override
  void putGoal(SavingsGoal goal) => writes.add('goal:${goal.name}');
  @override
  void contribute(SavingsGoal goal, int amount, Transaction t) => writes.add('contribute:${goal.name}:$amount');
  @override
  void putSettings(Map<String, Object?> settings) => writes.add('settings');
  @override
  Future<void> sync() async {}
}

AppState newAccount(FakeStore store) => AppState.live(auth: null)..bindAccount(const Account(uid: 'u1', name: 'Awa Koné', email: 'awa@exemple.ci'), store);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final loader = FontLoader('PlusJakartaSans');
    for (final w in [400, 500, 600, 700, 800]) {
      loader.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$w.ttf'));
    }
    await loader.load();
  });

  group('format', () {
    test('FCFA amounts use spaced thousands and a true minus sign', () {
      expect(fmt(351000), '351 000');
      expect(fcfaSigned(-12500), '−12 500 FCFA');
      expect(fmtSigned(650000), '+650 000');
      expect(fcfaSigned(0), '0\u00A0FCFA');
      expect(fmtShort(351000), '351 k');
      expect(fmtShort(1260000), '1,3 M');
    });
  });

  group('AppState (demo data)', () {
    test('month totals match the mockups', () {
      final s = AppState.demo();
      expect(s.income, 650000);
      expect(s.expense, 351000);
      expect(s.balance, 299000);
      expect(s.budgetLeft, 99000);
      expect((s.consumption * 100).round(), 78);
      expect(s.daysLeft, 21);
      expect(s.perDay, 4700);
    });

    test('70/90/100 % thresholds flag the 3 categories to watch', () {
      final s = AppState.demo();
      final w = {for (final b in s.watched) b.category.id: b.level};
      expect(w, {'loisirs': BudgetLevel.over, 'comm': BudgetLevel.warn90, 'alim': BudgetLevel.warn70});
    });

    test('adding an expense updates totals and is pending sync until synced', () {
      final s = AppState.demo();
      s.addTransaction(type: TxType.expense, categoryId: 'alim', amount: 5000, date: s.now, hasTime: true);
      expect(s.expense, 356000);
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
      s.saveBudget(global: 300000, caps: {'alim': 100000}, repeat: true);
      s.addTransaction(type: TxType.expense, categoryId: 'alim', amount: 75000, date: s.now, hasTime: true);
      s.addGoal(name: 'Fonds de sécurité', target: 500000, style: 'secu', monthly: 25000);
      s.contribute(s.goals.single, 10000);
      expect(store.writes, containsAllInOrder(['plan:${MonthPlan.key(s.year, s.month)}:300000', 'tx:alim:75000', 'goal:Fonds de sécurité', 'contribute:Fonds de sécurité:10000']));
      expect(s.watched.single.level, BudgetLevel.warn70);
      expect(s.pendingCount, 2);
    });

    test('a budget is carried over to the next months, and past months become archives', () {
      final store = FakeStore();
      final s = newAccount(store);
      final last = DateTime(s.year, s.month - 1, 15);
      store.listener!.onPlans({
        MonthPlan.key(last.year, last.month): const MonthPlan(global: 200000, caps: {'alim': 50000}),
      });
      store.listener!.onTransactions([
        Transaction(id: 'a', label: 'Marché', categoryId: 'alim', amount: 60000, type: TxType.expense, date: last),
        Transaction(id: 'b', label: 'Salaire', categoryId: 'salaire', amount: 400000, type: TxType.income, date: last),
      ], fromServer: true);
      expect(s.globalBudget, 200000);
      final a = s.lastClosedMonth!;
      expect((a.month, a.spent, a.income), (last.month, 60000, 400000));
      expect(a.overCategories, ['alim']);
      expect(s.lastSync, isNotNull);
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

    for (final route in [Routes.connexion, Routes.ajout, Routes.historique, Routes.notifications, Routes.budgetEdit, Routes.bilan, Routes.export, Routes.profil]) {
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
      for (final route in [Routes.home, Routes.historique, Routes.notifications, Routes.budgetEdit, Routes.bilan, Routes.export, Routes.profil]) {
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
      expect(s.goals.single.target, 500000);
      expect(find.text('Rentrée scolaire'), findsOneWidget);
    });

    testWidgets('saving an expense from the keypad returns home', (tester) async {
      await pump(tester, Routes.home);
      await tester.tap(find.bySemanticsLabel('Ajouter une opération'));
      await tester.pumpAndSettle();
      for (final k in ['5', '000']) {
        await tester.tap(find.bySemanticsLabel(k == '000' ? 'Trois zéros' : k));
        await tester.pump();
      }
      await tester.tap(find.text('Enregistrer la dépense'));
      await tester.pumpAndSettle();
      expect(find.text('Dernières opérations'), findsOneWidget);
      expect(find.textContaining('5\u00A0000\u00A0FCFA'), findsWidgets);
    });
  });
}
