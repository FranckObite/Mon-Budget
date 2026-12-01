import 'package:flutter/material.dart';

import '../app/icons.dart';
import 'models.dart';

/// Demo dataset matching the mockups. Replace with the Supabase/Firebase
/// repository once the backend is connected.
abstract final class DemoData {
  /// Demo clock: the mockups are drawn on 9 November 2026, 19:00.
  static final now = DateTime(2026, 11, 9, 19, 0);

  static const expenseCategories = <Category>[
    Category(id: 'alim', name: 'Alimentation', shortLabel: 'Alimentation', icon: AppIcons.cart, bg: Color(0xFFE3F1EE), fg: Color(0xFF1F7A8C), type: TxType.expense),
    Category(id: 'transport', name: 'Transport', shortLabel: 'Transport', icon: AppIcons.car, bg: Color(0xFFE4EAF5), fg: Color(0xFF1B3358), type: TxType.expense),
    Category(id: 'logement', name: 'Logement & factures', shortLabel: 'Logement', icon: AppIcons.house, bg: Color(0xFFE9EDF2), fg: Color(0xFF3B4A5E), type: TxType.expense, fixedCharge: true),
    Category(id: 'sante', name: 'Santé', shortLabel: 'Santé', icon: AppIcons.heart, bg: Color(0xFFFBE6EA), fg: Color(0xFFA3264A), type: TxType.expense),
    Category(id: 'comm', name: 'Communication & Internet', shortLabel: 'Communic.', icon: AppIcons.wifi, bg: Color(0xFFEEE7F7), fg: Color(0xFF5B3D8F), type: TxType.expense),
    Category(id: 'loisirs', name: 'Loisirs', shortLabel: 'Loisirs', icon: AppIcons.play, bg: Color(0xFFEAF0FA), fg: Color(0xFF2E4D80), type: TxType.expense),
    Category(id: 'epargne', name: 'Épargne', shortLabel: 'Épargne', icon: AppIcons.coins, bg: Color(0xFFFFF1DC), fg: Color(0xFF9A4A06), type: TxType.expense),
    Category(id: 'autre', name: 'Autres dépenses', shortLabel: 'Autres', icon: AppIcons.dots, bg: Color(0xFFF0F2F5), fg: Color(0xFF5B6B80), type: TxType.expense),
  ];

  static const incomeCategories = <Category>[
    Category(id: 'salaire', name: 'Salaires', shortLabel: 'Salaires', icon: AppIcons.briefcase, bg: Color(0xFFDDF2EC), fg: Color(0xFF0F7B5F), type: TxType.income),
    Category(id: 'commerce', name: 'Activités commerciales', shortLabel: 'Activités commerciales', icon: AppIcons.store, bg: Color(0xFFDDF2EC), fg: Color(0xFF0F7B5F), type: TxType.income),
    Category(id: 'presta', name: 'Prestations & services', shortLabel: 'Prestations', icon: AppIcons.wrench, bg: Color(0xFFDDF2EC), fg: Color(0xFF0F7B5F), type: TxType.income),
    Category(id: 'complem', name: 'Revenus complémentaires', shortLabel: 'Revenus complém.', icon: AppIcons.plusCircle, bg: Color(0xFFDDF2EC), fg: Color(0xFF0F7B5F), type: TxType.income),
    Category(id: 'autrerec', name: 'Autres recettes', shortLabel: 'Autres recettes', icon: AppIcons.download, bg: Color(0xFFDDF2EC), fg: Color(0xFF0F7B5F), type: TxType.income),
  ];

  static const defaultCaps = <String, int>{
    'alim': 120000, 'transport': 45000, 'logement': 150000, 'sante': 25000,
    'comm': 20000, 'loisirs': 30000, 'epargne': 50000, 'autre': 10000,
  };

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
    ArchivedMonth(year: 2026, month: 7, caps: defaultCaps,
      incomeByCategory: {'salaire': 550000, 'presta': 100000},
      spentByCategory: {'logement': 150000, 'alim': 112000, 'transport': 40000, 'sante': 10000, 'comm': 19000, 'loisirs': 26000, 'epargne': 30000, 'autre': 8000}),
    ArchivedMonth(year: 2026, month: 8, caps: defaultCaps,
      incomeByCategory: {'salaire': 550000, 'presta': 100000},
      spentByCategory: {'logement': 150000, 'alim': 128000, 'transport': 52000, 'sante': 14000, 'comm': 20000, 'loisirs': 48000, 'epargne': 40000, 'autre': 10000}),
    ArchivedMonth(year: 2026, month: 9, caps: defaultCaps,
      incomeByCategory: {'salaire': 550000, 'presta': 100000},
      spentByCategory: {'logement': 150000, 'alim': 110000, 'transport': 38000, 'sante': 9000, 'comm': 18000, 'loisirs': 32000, 'epargne': 40000, 'autre': 5000}),
    ArchivedMonth(year: 2026, month: 10, caps: defaultCaps,
      incomeByCategory: {'salaire': 550000, 'presta': 100000},
      spentByCategory: {'logement': 150000, 'alim': 124500, 'transport': 41000, 'sante': 12000, 'comm': 19500, 'loisirs': 36000, 'epargne': 50000, 'autre': 5000}),
  ];

  /// Monthly expense totals before the archived months (for the 6-month chart).
  static const olderMonthlyExpenses = <int, int>{6: 418000};

  /// First-half 2026 aggregates (January–June).
  static const firstHalfQuarters = <int>[1260000, 1210000];
  static const firstHalfIncome = 3900000;
  static const firstHalfSpentByCategory = <String, int>{
    'logement': 900000, 'alim': 690000, 'transport': 260000, 'sante': 80000,
    'comm': 120000, 'loisirs': 230000, 'epargne': 150000, 'autre': 40000,
  };

  /// Comparison references.
  static const previousWeekSpent = 150400;
  static const lastMonthSameDateSpent = 381500;
  static const lastMonthSameDateTransport = 24600;
  static const lastYearSameDateSpent = 4730000;

  static List<SavingsGoal> goals() => [
        SavingsGoal(id: 'secu', name: 'Fonds de sécurité', target: 1250000, saved: 600000, monthly: 50000, icon: AppIcons.shield, bg: const Color(0xFFE4EAF5), fg: const Color(0xFF1B3358), fill: const Color(0xFF1B3358)),
        SavingsGoal(id: 'ecole', name: 'Rentrée scolaire 2027', target: 500000, saved: 310000, deadlineMonths: 9, icon: AppIcons.school, bg: const Color(0xFFFFF1DC), fg: const Color(0xFF9A4A06), fill: const Color(0xFFE8A33D)),
        SavingsGoal(id: 'pc', name: 'Nouvel ordinateur', target: 800000, saved: 340000, monthly: 30000, icon: AppIcons.laptop, bg: const Color(0xFFE3F1EE), fg: const Color(0xFF145A68), fill: const Color(0xFF2A9D8F)),
      ];

  /// Advice shown in the month-end report for an over-spent category.
  static const tips = <String, String>{
    'loisirs': 'Limitez les sorties à 2 par semaine pour tenir Loisirs dans son budget.',
    'alim': 'Faites les courses en une fois au marché en début de semaine.',
    'transport': 'Regroupez vos trajets ou privilégiez les transports partagés.',
    'comm': 'Comparez les forfaits : un forfait mensuel revient moins cher que les recharges.',
    'sante': 'Prévoyez une petite réserve Santé pour les imprévus.',
    'autre': 'Classez ces dépenses dans une vraie catégorie pour mieux les suivre.',
  };
}
