import 'package:flutter/material.dart';

import 'catalog.dart';

enum TxType { expense, income }

/// A spending or income category from the spec (section 3.2 / 3.3).
class Category {
  const Category({
    required this.id,
    required this._name,
    required this._shortLabel,
    required this.icon,
    required this.bg,
    required this.fg,
    required this.type,
    this.fixedCharge = false,
    this.custom = false,
    this.archived = false,
    this.iconKey,
    this.colorKey,
  });

  final String id;
  final String _name;
  final String _shortLabel;

  /// Base categories are named in the app language; personal ones as typed.
  String get name => custom ? _name : Catalog.baseName(id) ?? _name;
  String get shortLabel => custom ? _shortLabel : Catalog.baseName(id, short: true) ?? _shortLabel;
  final String icon;
  final Color bg;
  final Color fg;
  final TxType type;

  /// Fixed monthly charge (rent, bills): shown as "payée" rather than with a pace warning.
  final bool fixedCharge;

  /// Money put aside (base « Épargne » category): its amount is a target to
  /// reach, not a ceiling, so reaching or passing it never raises an alert.
  bool get isSaving => id == 'epargne';

  /// Created by the user (stored in Firestore), as opposed to the base catalog.
  final bool custom;

  /// Hidden from the pickers but kept for the history, reports and stats.
  final bool archived;

  /// Keys of the chosen look in [Catalog.categoryIcons] / [Catalog.categoryColors] (custom only).
  final String? iconKey;
  final String? colorKey;

  bool get isExpense => type == TxType.expense;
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
    this.goalId,
    this.subcategoryId,
  });

  final String id;
  final String label;
  final String categoryId;

  /// Always positive, in [Money] units of the account's currency.
  final int amount;
  final TxType type;
  final DateTime date;
  final bool hasTime;
  final String note;
  bool pendingSync;

  /// Savings goal this deposit was made to (null for any other operation).
  final String? goalId;

  /// Optional finer split of the category (e.g. Transport › Travail).
  final String? subcategoryId;

  bool get isExpense => type == TxType.expense;
  int get signed => isExpense ? -amount : amount;
}

/// Optional subdivision of a category, created by the user (Transport ›
/// Travail, Église, Cours de violon…). Budgets stay per category: a
/// subcategory only tells where the money of the category went.
class Subcategory {
  const Subcategory({required this.id, required this.categoryId, required this.name, this.archived = false});

  final String id;
  final String categoryId;
  final String name;

  /// Hidden from the entry form; its operations keep it in the history.
  final bool archived;

  Subcategory copyWith({String? name, bool? archived}) => Subcategory(id: id, categoryId: categoryId, name: name ?? this.name, archived: archived ?? this.archived);

  Map<String, Object?> toMap() => {'id': id, 'categoryId': categoryId, 'name': name, 'archived': archived};

  /// Null when the stored entry is malformed.
  static Subcategory? fromMap(Object? m) {
    if (m is! Map) return null;
    final id = m['id'], cat = m['categoryId'], name = m['name'];
    if (id is! String || cat is! String || name is! String || name.trim().isEmpty) return null;
    return Subcategory(id: id, categoryId: cat, name: name.trim(), archived: m['archived'] == true);
  }
}

class SavingsGoal {
  SavingsGoal({required this.id, required this.name, required this.target, required this.saved, required this.style, this.monthly, this.deadline});

  final String id;
  final String name;
  final int target;
  int saved;

  /// Key into [Catalog.goalStyles].
  final String style;

  /// Planned monthly contribution (open-ended goal).
  final int? monthly;

  /// Month the goal should be reached (dated goal).
  final DateTime? deadline;

  GoalStyle get look => Catalog.goalStyle(style);
  String get icon => look.icon;
  Color get bg => look.bg;
  Color get fg => look.fg;
  Color get fill => look.fill;

  /// Whole months between [now] and the deadline (at least 1).
  int? monthsLeft(DateTime now) {
    final d = deadline;
    if (d == null) return null;
    final m = (d.year - now.year) * 12 + d.month - now.month;
    return m < 1 ? 1 : m;
  }
}

/// Budget of one month: global amount and per-category caps (spec 3.1).
class MonthPlan {
  const MonthPlan({required this.global, required this.caps});

  final int global;
  final Map<String, int> caps;

  static String key(int year, int month) => '$year-${month.toString().padLeft(2, '0')}';
}

/// A closed month kept for consultation (spec 3.7) and month-end report (spec 3.6).
class ArchivedMonth {
  const ArchivedMonth({required this.year, required this.month, required this.incomeByCategory, required this.spentByCategory, required this.caps});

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

  /// Categories that went past a defined cap (categories without a cap are not
  /// judged; saving more than planned is never "over").
  List<String> get overCategories => [
    for (final e in spentByCategory.entries)
      if (e.key != 'epargne' && (caps[e.key] ?? 0) > 0 && e.value > caps[e.key]!) e.key,
  ];
  int get cappedCount => caps.values.where((v) => v > 0).length;
  int get respectedCount => cappedCount - overCategories.length;
}

enum AlertLevel { info, reminder, report, warn70, warn90, over }

class AppNotification {
  const AppNotification({required this.title, required this.body, required this.time, required this.level, required this.group, required this.unread, required this.target});

  final String title;
  final String body;
  final String time;
  final AlertLevel level;
  final String group;
  final bool unread;

  /// Route name to open on tap.
  final String target;
}
