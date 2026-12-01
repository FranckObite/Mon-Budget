import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mon_budget/app/format.dart';
import 'package:mon_budget/app/router.dart';
import 'package:mon_budget/data/app_state.dart';
import 'package:mon_budget/data/models.dart';
import 'package:mon_budget/main.dart';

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
      expect(fmtShort(351000), '351 k');
      expect(fmtShort(1260000), '1,3 M');
    });
  });

  group('AppState (demo data)', () {
    test('month totals match the mockups', () {
      final s = AppState();
      expect(s.income, 650000);
      expect(s.expense, 351000);
      expect(s.balance, 299000);
      expect(s.budgetLeft, 99000);
      expect((s.consumption * 100).round(), 78);
      expect(s.daysLeft, 21);
      expect(s.perDay, 4700);
    });

    test('70/90/100 % thresholds flag the 3 categories to watch', () {
      final s = AppState();
      final w = {for (final b in s.watched) b.category.id: b.level};
      expect(w, {'loisirs': BudgetLevel.over, 'comm': BudgetLevel.warn90, 'alim': BudgetLevel.warn70});
    });

    test('adding an expense updates totals and is pending sync until synced', () {
      final s = AppState();
      s.addTransaction(type: TxType.expense, categoryId: 'alim', amount: 5000, date: s.now, hasTime: true);
      expect(s.expense, 356000);
      expect(s.pendingCount, 2);
      s.syncNow();
      expect(s.pendingCount, 0);
    });

    test('CSV export has one line per operation of the month', () {
      final s = AppState();
      final lines = s.transactionsCsv().trim().split('\n');
      expect(lines.first, startsWith('date;'));
      expect(lines.length - 1, s.monthTransactions().length);
    });
  });

  group('screens render on a 390×844 phone without overflow', () {
    Future<void> pump(WidgetTester tester, String route) async {
      tester.view.physicalSize = const Size(390 * 3, 844 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      HomeShell.tab.value = 0;
      await tester.pumpWidget(MonBudgetApp(state: AppState(), initialRoute: route));
      await tester.pumpAndSettle();
    }

    for (final route in [Routes.connexion, Routes.ajout, Routes.historique, Routes.notifications, Routes.budgetEdit, Routes.bilan, Routes.export, Routes.profil]) {
      testWidgets(route, (tester) async {
        await pump(tester, route);
        expect(tester.takeException(), isNull);
      });
    }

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
