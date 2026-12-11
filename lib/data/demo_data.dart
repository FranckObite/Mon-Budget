import '../app/format.dart';
import 'catalog.dart';
import 'models.dart';

/// Demo dataset matching the mockups (used by tests and `AppState.demo()`).
/// Real accounts start empty and load their data from Firestore.
abstract final class DemoData {
  /// Demo clock: the mockups are drawn on 9 November 2026, 19:00.
  static final now = DateTime(2026, 11, 9, 19, 0);

  /// Amounts below are in FCFA, scaled to [Money] units.
  static const u = Money.scale;

  static const expenseCategories = Catalog.expenseCategories;
  static const incomeCategories = Catalog.incomeCategories;

  static const defaultCaps = <String, int>{'alim': 120000 * u, 'transport': 45000 * u, 'logement': 150000 * u, 'sante': 25000 * u, 'comm': 20000 * u, 'loisirs': 30000 * u, 'epargne': 50000 * u, 'autre': 10000 * u};

  static List<Transaction> novemberTransactions() {
    var n = 0;
    Transaction e(int day, int h, int m, String label, String cat, int amount, {bool time = true, bool pending = false, String? sub}) => Transaction(
      id: 'seed-${n++}',
      label: label,
      categoryId: cat,
      amount: amount,
      type: TxType.expense,
      date: DateTime(2026, 11, day, h, m),
      hasTime: time,
      pendingSync: pending,
      subcategoryId: sub,
    );
    Transaction i(int day, String label, String cat, int amount) =>
        Transaction(id: 'seed-${n++}', label: label, categoryId: cat, amount: amount, type: TxType.income, date: DateTime(2026, 11, day, 9, 0), hasTime: false);
    return [
      e(9, 18, 42, 'Marché de Cocody', 'alim', 12500 * u, pending: true),
      e(9, 8, 15, 'Taxi compteur', 'transport', 3000 * u, sub: 'sub-travail'),
      i(8, 'Remboursement Awa', 'autrerec', 25000 * u),
      e(8, 20, 10, 'Maquis Le Baobab', 'loisirs', 8000 * u),
      e(8, 11, 0, 'Forfait internet mobile', 'comm', 10000 * u, time: false),
      e(7, 17, 30, 'Pharmacie du Plateau', 'sante', 4500 * u),
      e(7, 12, 5, 'Supermarché', 'alim', 27000 * u),
      e(6, 18, 20, 'Marché d’Adjamé', 'alim', 18000 * u),
      e(6, 7, 50, 'Gbaka', 'transport', 1500 * u, sub: 'sub-travail'),
      i(5, 'Prestation site web', 'presta', 75000 * u),
      e(5, 21, 0, 'Cinéma', 'loisirs', 6000 * u),
      e(4, 19, 10, 'Boutique du quartier', 'alim', 15500 * u),
      e(4, 9, 30, 'Recharge téléphone', 'comm', 8500 * u),
      e(3, 18, 0, 'Supermarché', 'alim', 29000 * u),
      e(3, 8, 10, 'Taxi', 'transport', 5500 * u, sub: 'sub-eglise'),
      e(3, 22, 0, 'Concert', 'loisirs', 19500 * u),
      e(2, 10, 0, 'Carburant', 'transport', 6000 * u),
      e(2, 15, 0, 'Divers', 'autre', 1500 * u),
      i(1, 'Salaire de novembre', 'salaire', 550000 * u),
      e(1, 9, 0, 'Loyer', 'logement', 120000 * u, time: false),
      e(1, 9, 5, 'Facture d’électricité', 'logement', 22000 * u, time: false),
      e(1, 9, 10, 'Facture d’eau', 'logement', 8000 * u, time: false),
      e(1, 9, 15, 'Virement épargne', 'epargne', 25000 * u, time: false),
    ];
  }

  static const archives = <ArchivedMonth>[
    ArchivedMonth(
      year: 2026,
      month: 7,
      caps: defaultCaps,
      incomeByCategory: {'salaire': 550000 * u, 'presta': 100000 * u},
      spentByCategory: {'logement': 150000 * u, 'alim': 112000 * u, 'transport': 40000 * u, 'sante': 10000 * u, 'comm': 19000 * u, 'loisirs': 26000 * u, 'epargne': 30000 * u, 'autre': 8000 * u},
    ),
    ArchivedMonth(
      year: 2026,
      month: 8,
      caps: defaultCaps,
      incomeByCategory: {'salaire': 550000 * u, 'presta': 100000 * u},
      spentByCategory: {'logement': 150000 * u, 'alim': 128000 * u, 'transport': 52000 * u, 'sante': 14000 * u, 'comm': 20000 * u, 'loisirs': 48000 * u, 'epargne': 40000 * u, 'autre': 10000 * u},
    ),
    ArchivedMonth(
      year: 2026,
      month: 9,
      caps: defaultCaps,
      incomeByCategory: {'salaire': 550000 * u, 'presta': 100000 * u},
      spentByCategory: {'logement': 150000 * u, 'alim': 110000 * u, 'transport': 38000 * u, 'sante': 9000 * u, 'comm': 18000 * u, 'loisirs': 32000 * u, 'epargne': 40000 * u, 'autre': 5000 * u},
    ),
    ArchivedMonth(
      year: 2026,
      month: 10,
      caps: defaultCaps,
      incomeByCategory: {'salaire': 550000 * u, 'presta': 100000 * u},
      spentByCategory: {'logement': 150000 * u, 'alim': 124500 * u, 'transport': 41000 * u, 'sante': 12000 * u, 'comm': 19500 * u, 'loisirs': 36000 * u, 'epargne': 50000 * u, 'autre': 5000 * u},
    ),
  ];

  /// Monthly expense totals before the archived months (for the 6-month chart).
  static const olderMonthlyExpenses = <int, int>{6: 418000 * u};

  /// First-half 2026 aggregates (January–June).
  static const firstHalfQuarters = <int>[1260000 * u, 1210000 * u];
  static const firstHalfIncome = 3900000 * u;
  static const firstHalfSpentByCategory = <String, int>{'logement': 900000 * u, 'alim': 690000 * u, 'transport': 260000 * u, 'sante': 80000 * u, 'comm': 120000 * u, 'loisirs': 230000 * u, 'epargne': 150000 * u, 'autre': 40000 * u};

  /// Comparison references.
  static const previousWeekSpent = 150400 * u;
  static const lastMonthSameDateSpent = 381500 * u;
  static const lastMonthSameDateTransport = 24600 * u;
  static const lastYearSameDateSpent = 4730000 * u;

  /// Subcategories of the dataset: Transport split between work and church.
  static List<Subcategory> subcategories() => [
    const Subcategory(id: 'sub-travail', categoryId: 'transport', name: 'Travail'),
    const Subcategory(id: 'sub-eglise', categoryId: 'transport', name: 'Église'),
  ];

  static List<SavingsGoal> goals() => [
    SavingsGoal(id: 'secu', name: 'Fonds de sécurité', target: 1250000 * u, saved: 600000 * u, monthly: 50000 * u, style: 'secu'),
    SavingsGoal(id: 'ecole', name: 'Rentrée scolaire 2027', target: 500000 * u, saved: 310000 * u, deadline: DateTime(2027, 8), style: 'ecole'),
    SavingsGoal(id: 'pc', name: 'Nouvel ordinateur', target: 800000 * u, saved: 340000 * u, monthly: 30000 * u, style: 'pc'),
  ];
}
