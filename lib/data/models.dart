import 'package:flutter/material.dart';

enum TxType { expense, income }

/// A spending or income category from the spec (section 3.2 / 3.3).
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.shortLabel,
    required this.icon,
    required this.bg,
    required this.fg,
    required this.type,
    this.fixedCharge = false,
  });

  final String id;
  final String name;
  final String shortLabel;
  final String icon;
  final Color bg;
  final Color fg;
  final TxType type;

  /// Fixed monthly charge (rent, bills): shown as "payée" rather than with a pace warning.
  final bool fixedCharge;
}

class Transaction {
  Transaction({
    required this.id,
    required this.label,
    required this.categoryId,
    required this.amount,
    required this.type,
    required this.date,
    this.hasTime = true,
    this.note = '',
    this.pendingSync = false,
  });

  final String id;
  final String label;
  final String categoryId;

  /// Always positive, in FCFA.
  final int amount;
  final TxType type;
  final DateTime date;
  final bool hasTime;
  final String note;
  bool pendingSync;

  bool get isExpense => type == TxType.expense;
  int get signed => isExpense ? -amount : amount;
}

class SavingsGoal {
  SavingsGoal({
    required this.id,
    required this.name,
    required this.target,
    required this.saved,
    required this.icon,
    required this.bg,
    required this.fg,
    required this.fill,
    this.monthly,
    this.deadlineMonths,
  });

  final String id;
  final String name;
  final int target;
  int saved;
  final String icon;
  final Color bg;
  final Color fg;
  final Color fill;

  /// Planned monthly contribution (open-ended goal).
  final int? monthly;

  /// Months left before the goal date (dated goal).
  final int? deadlineMonths;
}

/// A closed month kept for consultation (spec 3.7) and month-end report (spec 3.6).
class ArchivedMonth {
  const ArchivedMonth({
    required this.year,
    required this.month,
    required this.incomeByCategory,
    required this.spentByCategory,
    required this.caps,
  });

  final int year;
  final int month;
  final Map<String, int> incomeByCategory;
  final Map<String, int> spentByCategory;
  final Map<String, int> caps;

  int get income => incomeByCategory.values.fold(0, (a, b) => a + b);
  int get spent => spentByCategory.values.fold(0, (a, b) => a + b);
  int get budget => caps.values.fold(0, (a, b) => a + b);
  int get balance => income - spent;
  int get saved => spentByCategory['epargne'] ?? 0;

  List<String> get overCategories =>
      [for (final e in spentByCategory.entries) if (e.value > (caps[e.key] ?? 0)) e.key];
  int get respectedCount => caps.length - overCategories.length;
}

enum AlertLevel { info, reminder, report, warn70, warn90, over }

class AppNotification {
  const AppNotification({
    required this.title,
    required this.body,
    required this.time,
    required this.level,
    required this.group,
    required this.unread,
    required this.target,
  });

  final String title;
  final String body;
  final String time;
  final AlertLevel level;
  final String group;
  final bool unread;

  /// Route name to open on tap.
  final String target;
}
