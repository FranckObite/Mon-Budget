import 'catalog.dart';
import 'models.dart';

/// Demo dataset matching the mockups (used by tests and `AppState.demo()`).
/// Real accounts start empty and load their data from Firestore.
abstract final class DemoData {
  /// Demo clock: the mockups are drawn on 9 November 2026, 19:00.
  static final now = DateTime(2026, 11, 9, 19, 0);

  static const expenseCategories = Catalog.expenseCategories;
  static const incomeCategories = Catalog.incomeCategories;

  static const defaultCaps = <String, int>{'alim': 120000, 'transport': 45000, 'logement': 150000, 'sante': 25000, 'comm': 20000, 'loisirs': 30000, 'epargne': 50000, 'autre': 10000};

  static List<Transaction> novemberTransactions() {
    var n = 0;
    Transaction e(int day, int h, int m, String label, String cat, int amount, {bool time = true, bool pending = false}) =>
        Transaction(id: 'seed-${n++}', label: label, categoryId: cat, amount: amount, type: TxType.expense, date: DateTime(2026, 11, day, h, m), hasTime: time, pendingSync: pending);
    Transaction i(int day, String label, String cat, int amount) =>
        Transaction(id: 'seed-${n++}', label: label, categoryId: cat, amount: amount, type: TxType.income, date: DateTime(2026, 11, day, 9, 0), hasTime: false);
    return [
      e(9, 18, 42, 'Marché de Cocody', 'alim', 12500, pending: true),
      e(9, 8, 15, 'Taxi compteur', 'transport', 3000),
      i(8, 'Remboursement Awa', 'autrerec', 25000),
      e(8, 20, 10, 'Maquis Le Baobab', 'loisirs', 8000),
      e(8, 11, 0, 'Forfait internet mobile', 'comm', 10000, time: false),
      e(7, 17, 30, 'Pharmacie du Plateau', 'sante', 4500),
      e(7, 12, 5, 'Supermarché', 'alim', 27000),
      e(6, 18, 20, 'Marché d’Adjamé', 'alim', 18000),
      e(6, 7, 50, 'Gbaka', 'transport', 1500),
      i(5, 'Prestation site web', 'presta', 75000),
      e(5, 21, 0, 'Cinéma', 'loisirs', 6000),
      e(4, 19, 10, 'Boutique du quartier', 'alim', 15500),
      e(4, 9, 30, 'Recharge téléphone', 'comm', 8500),
      e(3, 18, 0, 'Supermarché', 'alim', 29000),
      e(3, 8, 10, 'Taxi', 'transport', 5500),
      e(3, 22, 0, 'Concert', 'loisirs', 19500),
      e(2, 10, 0, 'Carburant', 'transport', 6000),
      e(2, 15, 0, 'Divers', 'autre', 1500),
      i(1, 'Salaire de novembre', 'salaire', 550000),
      e(1, 9, 0, 'Loyer', 'logement', 120000, time: false),
      e(1, 9, 5, 'Facture d’électricité', 'logement', 22000, time: false),
      e(1, 9, 10, 'Facture d’eau', 'logement', 8000, time: false),
      e(1, 9, 15, 'Virement épargne', 'epargne', 25000, time: false),
    ];
  }

  static const archives = <ArchivedMonth>[
    ArchivedMonth(
      year: 2026,
      month: 7,
      caps: defaultCaps,
      incomeByCategory: {'salaire': 550000, 'presta': 100000},
      spentByCategory: {'logement': 150000, 'alim': 112000, 'transport': 40000, 'sante': 10000, 'comm': 19000, 'loisirs': 26000, 'epargne': 30000, 'autre': 8000},
    ),
    ArchivedMonth(
      year: 2026,
      month: 8,
      caps: defaultCaps,
      incomeByCategory: {'salaire': 550000, 'presta': 100000},
      spentByCategory: {'logement': 150000, 'alim': 128000, 'transport': 52000, 'sante': 14000, 'comm': 20000, 'loisirs': 48000, 'epargne': 40000, 'autre': 10000},
    ),
    ArchivedMonth(
      year: 2026,
      month: 9,
      caps: defaultCaps,
      incomeByCategory: {'salaire': 550000, 'presta': 100000},
      spentByCategory: {'logement': 150000, 'alim': 110000, 'transport': 38000, 'sante': 9000, 'comm': 18000, 'loisirs': 32000, 'epargne': 40000, 'autre': 5000},
    ),
    ArchivedMonth(
      year: 2026,
      month: 10,
      caps: defaultCaps,
      incomeByCategory: {'salaire': 550000, 'presta': 100000},
      spentByCategory: {'logement': 150000, 'alim': 124500, 'transport': 41000, 'sante': 12000, 'comm': 19500, 'loisirs': 36000, 'epargne': 50000, 'autre': 5000},
    ),
  ];

  /// Monthly expense totals before the archived months (for the 6-month chart).
  static const olderMonthlyExpenses = <int, int>{6: 418000};

  /// First-half 2026 aggregates (January–June).
  static const firstHalfQuarters = <int>[1260000, 1210000];
  static const firstHalfIncome = 3900000;
  static const firstHalfSpentByCategory = <String, int>{'logement': 900000, 'alim': 690000, 'transport': 260000, 'sante': 80000, 'comm': 120000, 'loisirs': 230000, 'epargne': 150000, 'autre': 40000};

  /// Comparison references.
  static const previousWeekSpent = 150400;
  static const lastMonthSameDateSpent = 381500;
  static const lastMonthSameDateTransport = 24600;
  static const lastYearSameDateSpent = 4730000;

  static List<SavingsGoal> goals() => [
    SavingsGoal(id: 'secu', name: 'Fonds de sécurité', target: 1250000, saved: 600000, monthly: 50000, style: 'secu'),
    SavingsGoal(id: 'ecole', name: 'Rentrée scolaire 2027', target: 500000, saved: 310000, deadline: DateTime(2027, 8), style: 'ecole'),
    SavingsGoal(id: 'pc', name: 'Nouvel ordinateur', target: 800000, saved: 340000, monthly: 30000, style: 'pc'),
  ];
}
