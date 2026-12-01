import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../app/format.dart';
import 'demo_data.dart';
import 'models.dart';

enum BudgetLevel { ok, warn70, warn90, over, fixedPaid }

class CategoryBudget {
  const CategoryBudget(this.category, this.spent, this.cap);

  final Category category;
  final int spent;
  final int cap;

  double get ratio => cap == 0 ? (spent > 0 ? 2 : 0) : spent / cap;
  int get left => cap - spent;

  BudgetLevel get level {
    if (category.fixedCharge && spent >= cap && cap > 0) return BudgetLevel.fixedPaid;
    if (ratio > 1) return BudgetLevel.over;
    if (ratio >= 0.9) return BudgetLevel.warn90;
    if (ratio >= 0.7) return BudgetLevel.warn70;
    return BudgetLevel.ok;
  }

  bool get needsAttention => level == BudgetLevel.over || level == BudgetLevel.warn90 || level == BudgetLevel.warn70;
}

enum StatsPeriod { week, month, year }

class ChartBar {
  const ChartBar(this.label, this.value);
  final String label;
  final int value;
}

class Slice {
  const Slice(this.name, this.ratio);
  final String name;
  final double ratio;
}

class OverItem {
  const OverItem(this.name, this.detail, this.badge, this.level);
  final String name;
  final String detail;
  final String badge;
  final BudgetLevel level;
}

class StatsData {
  const StatsData({
    required this.caption,
    required this.total,
    required this.delta,
    required this.deltaUp,
    required this.chartNote,
    required this.bars,
    required this.income,
    required this.expense,
    required this.slices,
    required this.overs,
    required this.insight,
  });

  final String caption;
  final int total;
  final String delta;
  final bool deltaUp;
  final String chartNote;
  final List<ChartBar> bars;
  final int income;
  final int expense;
  final List<Slice> slices;
  final List<OverItem> overs;
  final String insight;
}

/// Single source of truth for the app (in memory, offline-first).
///
/// Every write marks the operation as "pending sync" until [syncNow] runs:
/// the future Supabase/Firebase repository plugs in there.
class AppState extends ChangeNotifier {
  AppState()
      : _txs = DemoData.novemberTransactions(),
        _caps = Map.of(DemoData.defaultCaps),
        _goals = DemoData.goals();

  final List<Transaction> _txs;
  Map<String, int> _caps;
  int _globalBudget = 450000;
  final List<SavingsGoal> _goals;
  int _idSeq = 0;

  DateTime get now => DemoData.now;
  int get year => now.year;
  int get month => now.month;

  // ---- Preferences -------------------------------------------------------
  bool hideAmounts = false;
  bool dailyReminder = true;
  bool monthEndReport = true;
  bool autoBackup = true;
  bool appLock = true;
  bool hideOnStart = false;
  bool repeatBudget = true;
  bool savingTipDismissed = false;
  bool _notificationsRead = false;
  DateTime lastSync = DemoData.now.subtract(const Duration(minutes: 2));
  final Set<int> thresholds = {70, 90, 100};

  void toggleHide() => _set(() => hideAmounts = !hideAmounts);
  void setDailyReminder(bool v) => _set(() => dailyReminder = v);
  void setMonthEndReport(bool v) => _set(() => monthEndReport = v);
  void setAutoBackup(bool v) => _set(() => autoBackup = v);
  void setAppLock(bool v) => _set(() => appLock = v);
  void setHideOnStart(bool v) => _set(() => hideOnStart = v);
  void toggleThreshold(int t) => _set(() => thresholds.contains(t) ? thresholds.remove(t) : thresholds.add(t));
  void markNotificationsRead() => _set(() => _notificationsRead = true);
  void dismissSavingTip() => _set(() => savingTipDismissed = true);

  void _set(VoidCallback f) {
    f();
    notifyListeners();
  }

  /// Masks an amount string when the eye toggle is on.
  String mask(String s) => hideAmounts ? '••••' : s;

  // ---- Categories --------------------------------------------------------
  List<Category> get expenseCategories => DemoData.expenseCategories;
  List<Category> get incomeCategories => DemoData.incomeCategories;

  Category category(String id) =>
      [...DemoData.expenseCategories, ...DemoData.incomeCategories].firstWhere((c) => c.id == id);

  // ---- Transactions ------------------------------------------------------
  List<Transaction> get allTransactions => List.unmodifiable(_txs..sort((a, b) => b.date.compareTo(a.date)));

  List<Transaction> monthTransactions([int? y, int? m]) =>
      allTransactions.where((t) => t.date.year == (y ?? year) && t.date.month == (m ?? month)).toList();

  int get pendingCount => _txs.where((t) => t.pendingSync).length;

  void addTransaction({required TxType type, required String categoryId, required int amount, required DateTime date, required bool hasTime, String note = ''}) {
    final cat = category(categoryId);
    _txs.add(Transaction(
      id: 'local-${_idSeq++}',
      label: note.trim().isEmpty ? cat.name : note.trim(),
      categoryId: categoryId,
      amount: amount,
      type: type,
      date: date,
      hasTime: hasTime,
      note: note.trim(),
      pendingSync: true,
    ));
    _notificationsRead = false;
    notifyListeners();
  }

  void syncNow() {
    for (final t in _txs) {
      t.pendingSync = false;
    }
    lastSync = now;
    notifyListeners();
  }

  // ---- Month totals ------------------------------------------------------
  int get income => monthTransactions().where((t) => !t.isExpense).fold(0, (a, t) => a + t.amount);
  int get expense => monthTransactions().where((t) => t.isExpense).fold(0, (a, t) => a + t.amount);
  int get balance => income - expense;
  int get globalBudget => _globalBudget;
  int get budgetLeft => _globalBudget - expense;
  double get consumption => _globalBudget == 0 ? 0 : expense / _globalBudget;
  int get daysLeft => daysInMonth(year, month) - now.day;
  double get monthElapsed => now.day / daysInMonth(year, month);
  int get perDay => daysLeft <= 0 ? math.max(0, budgetLeft) : (math.max(0, budgetLeft) / daysLeft / 100).round() * 100;

  int spentIn(String categoryId, [int? y, int? m]) => monthTransactions(y, m)
      .where((t) => t.isExpense && t.categoryId == categoryId)
      .fold(0, (a, t) => a + t.amount);

  Map<String, int> get caps => Map.unmodifiable(_caps);

  List<CategoryBudget> get budgets => [
        for (final c in expenseCategories) CategoryBudget(c, spentIn(c.id), _caps[c.id] ?? 0),
      ];

  List<CategoryBudget> archivedBudgets(ArchivedMonth a) => [
        for (final c in expenseCategories) CategoryBudget(c, a.spentByCategory[c.id] ?? 0, a.caps[c.id] ?? 0),
      ];

  /// Categories past a threshold, most severe first.
  List<CategoryBudget> get watched {
    final list = budgets.where((b) => b.needsAttention).toList()
      ..sort((a, b) => b.ratio.compareTo(a.ratio));
    return list;
  }

  void saveBudget({required int global, required Map<String, int> caps, required bool repeat}) {
    _globalBudget = global;
    _caps = Map.of(caps);
    repeatBudget = repeat;
    notifyListeners();
  }

  // ---- Archives ----------------------------------------------------------
  List<ArchivedMonth> get archives => DemoData.archives.reversed.toList();

  ArchivedMonth? archive(int y, int m) {
    for (final a in DemoData.archives) {
      if (a.year == y && a.month == m) return a;
    }
    return null;
  }

  ArchivedMonth get lastClosedMonth => DemoData.archives.last;

  // ---- Savings -----------------------------------------------------------
  List<SavingsGoal> get goals => List.unmodifiable(_goals);
  int get totalSaved => _goals.fold(0, (a, g) => a + g.saved);
  int get savedThisMonth => spentIn('epargne');

  void contribute(SavingsGoal goal, int amount) {
    goal.saved += amount;
    _txs.add(Transaction(
      id: 'local-${_idSeq++}',
      label: 'Versement · ${goal.name}',
      categoryId: 'epargne',
      amount: amount,
      type: TxType.expense,
      date: now,
      pendingSync: true,
    ));
    notifyListeners();
  }

  // ---- Notifications (spec 3.6) -----------------------------------------
  List<AppNotification> get notifications {
    final list = <AppNotification>[];
    for (final b in watched) {
      final name = b.category.name;
      final daysTxt = '$daysLeft jours';
      switch (b.level) {
        case BudgetLevel.over when thresholds.contains(100):
          list.add(AppNotification(title: '$name : budget dépassé (100 %)', body: '${fmt(b.spent)} / ${fmt(b.cap)} FCFA · dépassement de ${fcfa(-b.left)}', time: '20:12', level: AlertLevel.over, group: 'Aujourd’hui', unread: !_notificationsRead, target: '/budgets'));
        case BudgetLevel.warn90 when thresholds.contains(90):
          list.add(AppNotification(title: '$name : 90 % atteint', body: 'Il reste ${fcfa(b.left)} pour $daysTxt', time: '09:40', level: AlertLevel.warn90, group: 'Aujourd’hui', unread: !_notificationsRead, target: '/budgets'));
        case BudgetLevel.warn70 when thresholds.contains(70):
          list.add(AppNotification(title: '$name : 70 % atteint', body: 'Il reste ${fcfa(b.left)} pour $daysTxt, soit ${fcfa((b.left / math.max(1, daysLeft) / 10).round() * 10)}/jour', time: '12:05', level: AlertLevel.warn70, group: 'Hier', unread: false, target: '/budgets'));
        default:
          break;
      }
    }
    if (dailyReminder) {
      list.add(AppNotification(title: 'Rappel : vos opérations du jour', body: 'Avez-vous noté vos dépenses ? Cela prend 10 secondes.', time: '20:00', level: AlertLevel.reminder, group: 'Hier', unread: !_notificationsRead, target: '/ajout'));
    }
    if (monthEndReport) {
      final a = lastClosedMonth;
      list.add(AppNotification(title: 'Votre bilan ${_ofMonth(a.month)} est prêt', body: 'Solde du mois ${fcfaSigned(a.balance)} · ${a.respectedCount} budgets sur ${a.caps.length} respectés', time: '08:00', level: AlertLevel.report, group: '${dayNames[DateTime(year, month, 1).weekday - 1]} 1er ${monthNames[month - 1]}', unread: false, target: '/bilan'));
    }
    return list;
  }

  int get unreadCount => notifications.where((n) => n.unread).length;

  static String _ofMonth(int m) {
    final name = monthNames[m - 1];
    return (name.startsWith('a') || name.startsWith('o')) ? 'd’$name' : 'de $name';
  }

  String ofMonth(int m) => _ofMonth(m);

  // ---- Statistics (spec 3.5) ---------------------------------------------
  StatsData stats(StatsPeriod p) => switch (p) {
        StatsPeriod.week => _weekStats(),
        StatsPeriod.month => _monthStats(),
        StatsPeriod.year => _yearStats(),
      };

  List<Slice> _slices(Map<String, int> byCat) {
    final total = byCat.values.fold(0, (a, b) => a + b);
    if (total == 0) return const [];
    final sorted = byCat.entries.where((e) => e.value > 0).toList()..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted.take(4).toList();
    final rest = sorted.skip(4).fold(0, (a, e) => a + e.value);
    return [
      for (final e in top) Slice(_shortName(e.key), e.value / total),
      if (rest > 0) Slice('Autres', rest / total),
    ];
  }

  String _shortName(String id) => switch (id) {
        'logement' => 'Logement',
        'comm' => 'Communication',
        'autre' => 'Autres dépenses',
        _ => category(id).name,
      };

  String _delta(int current, int reference, String suffix) {
    if (reference == 0) return '—';
    final d = ((current - reference) / reference * 100).round();
    return '${d >= 0 ? '+' : minus}${d.abs()} % $suffix';
  }

  List<OverItem> _currentOvers() => [
        for (final b in watched)
          OverItem(
            b.category.name,
            b.level == BudgetLevel.over ? 'Dépassé de ${fcfa(-b.left)}' : 'Reste ${fcfa(b.left)}',
            pct(b.ratio),
            b.level,
          ),
      ];

  StatsData _weekStats() {
    final today = dayOnly(now);
    final days = [for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))];
    final exp = allTransactions.where((t) => t.isExpense && !dayOnly(t.date).isBefore(days.first) && !dayOnly(t.date).isAfter(today)).toList();
    final inc = allTransactions.where((t) => !t.isExpense && !dayOnly(t.date).isBefore(days.first) && !dayOnly(t.date).isAfter(today)).fold(0, (a, t) => a + t.amount);
    final perDay = {for (final d in days) d: 0};
    final byCat = <String, int>{};
    for (final t in exp) {
      perDay[dayOnly(t.date)] = perDay[dayOnly(t.date)]! + t.amount;
      byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount;
    }
    final total = exp.fold(0, (a, t) => a + t.amount);
    final weekend = perDay.entries.where((e) => e.key.weekday >= 6).fold(0, (a, e) => a + e.value);
    final first = days.first;
    final caption = first.month == today.month
        ? 'Dépenses du ${first.day} au ${today.day} ${monthNames[today.month - 1]}'
        : 'Dépenses du ${first.day} ${monthAbbr[first.month - 1]} au ${today.day} ${monthAbbr[today.month - 1]}';
    final topCat = byCat.entries.isEmpty ? null : (byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first;
    return StatsData(
      caption: caption,
      total: total,
      delta: _delta(total, DemoData.previousWeekSpent, 'vs sem. préc.'),
      deltaUp: total > DemoData.previousWeekSpent,
      chartNote: 'Évolution quotidienne des dépenses',
      bars: [for (final d in days) ChartBar(dayShort[d.weekday - 1], perDay[d]!)],
      income: inc,
      expense: total,
      slices: _slices(byCat),
      overs: _currentOvers(),
      insight: total == 0
          ? 'Aucune dépense cette semaine.'
          : 'Le week-end concentre ${(weekend / total * 100).round()} % de vos dépenses de la semaine. '
              '${topCat == null ? '' : '${_shortName(topCat.key)} est votre premier poste (${fcfa(topCat.value)}).'}',
    );
  }

  StatsData _monthStats() {
    final byCat = {for (final c in expenseCategories) c.id: spentIn(c.id)};
    final bars = <ChartBar>[];
    for (var k = 5; k >= 0; k--) {
      final m = DateTime(year, month - k, 1);
      final a = archive(m.year, m.month);
      final v = k == 0 ? expense : a?.spent ?? DemoData.olderMonthlyExpenses[m.month] ?? 0;
      bars.add(ChartBar(monthShort[m.month - 1], v));
    }
    final overs = _currentOvers();
    final over = watched.where((b) => b.level == BudgetLevel.over).toList();
    final transport = spentIn('transport');
    final transportDelta = ((1 - transport / DemoData.lastMonthSameDateTransport) * 100).round();
    final first = over.isEmpty
        ? 'Tous vos budgets sont respectés à ce jour.'
        : '${over.first.category.name} dépasse déjà son budget de ${fcfa(-over.first.left)}.';
    final second = transportDelta > 0
        ? ' Bonne nouvelle : Transport est $transportDelta % en dessous ${_ofMonth(DateTime(year, month - 1).month)} à la même date.'
        : '';
    return StatsData(
      caption: 'Dépenses ${_ofMonth(month)} (en cours)',
      total: expense,
      delta: _delta(expense, DemoData.lastMonthSameDateSpent, 'vs le ${now.day} ${monthAbbr[DateTime(year, month - 1).month - 1]}'),
      deltaUp: expense > DemoData.lastMonthSameDateSpent,
      chartNote: 'Évolution mensuelle des dépenses',
      bars: bars,
      income: income,
      expense: expense,
      slices: _slices(byCat),
      overs: overs,
      insight: first + second,
    );
  }

  StatsData _yearStats() {
    int monthSpent(int m) => m == month ? expense : archive(year, m)?.spent ?? 0;
    final q3 = monthSpent(7) + monthSpent(8) + monthSpent(9);
    final q4 = monthSpent(10) + monthSpent(11) + (month == 12 ? expense : 0);
    final quarters = [...DemoData.firstHalfQuarters, q3, q4];
    final total = quarters.fold(0, (a, b) => a + b);
    final byCat = Map.of(DemoData.firstHalfSpentByCategory);
    for (final a in DemoData.archives) {
      a.spentByCategory.forEach((k, v) => byCat[k] = (byCat[k] ?? 0) + v);
    }
    for (final c in expenseCategories) {
      byCat[c.id] = (byCat[c.id] ?? 0) + spentIn(c.id);
    }
    final inc = DemoData.firstHalfIncome + DemoData.archives.fold<int>(0, (a, m) => a + m.income) + income;
    final overCount = <String, List<int>>{};
    for (final a in DemoData.archives) {
      for (final id in a.overCategories) {
        (overCount[id] ??= []).add(a.month);
      }
    }
    for (final b in watched.where((b) => b.level == BudgetLevel.over)) {
      (overCount[b.category.id] ??= []).add(month);
    }
    final overs = (overCount.entries.toList()..sort((a, b) => b.value.length.compareTo(a.value.length)))
        .map((e) => OverItem(
              category(e.key).name,
              'Dépassé en ${e.value.map((m) => monthNames[m - 1]).join(', ')}',
              '${e.value.length} mois',
              e.value.length >= 2 ? BudgetLevel.over : BudgetLevel.warn90,
            ))
        .toList();
    final peak = DemoData.archives.reduce((a, b) => a.spent >= b.spent ? a : b);
    return StatsData(
      caption: 'Dépenses $year (à date)',
      total: total,
      delta: _delta(total, DemoData.lastYearSameDateSpent, 'vs ${year - 1}'),
      deltaUp: total > DemoData.lastYearSameDateSpent,
      chartNote: 'Évolution par trimestre',
      bars: [for (var i = 0; i < quarters.length; i++) ChartBar('T${i + 1}', quarters[i])],
      income: inc,
      expense: total,
      slices: _slices(byCat),
      overs: overs,
      insight: 'Votre mois le plus dépensier a été ${monthNames[peak.month - 1]} (${fcfa(peak.spent)}). '
          'Un objectif d’épargne dédié lisserait ce pic l’an prochain.',
    );
  }

  // ---- Export (spec 3.7) -------------------------------------------------
  String transactionsCsv() {
    final b = StringBuffer('date;heure;type;categorie;libelle;montant_fcfa;note\n');
    for (final t in monthTransactions().reversed) {
      final d = t.date;
      b.writeln([
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
        t.hasTime ? hhmm(d) : '',
        t.isExpense ? 'depense' : 'revenu',
        category(t.categoryId).name,
        t.label.replaceAll(';', ','),
        t.signed,
        t.note.replaceAll(';', ','),
      ].join(';'));
    }
    return b.toString();
  }

  String budgetCsv() {
    final b = StringBuffer('categorie;prevu_fcfa;realise_fcfa;ecart_fcfa;taux\n');
    for (final x in budgets) {
      b.writeln('${x.category.name};${x.cap};${x.spent};${x.left};${(x.ratio * 100).round()}%');
    }
    b.writeln('Total;$globalBudget;$expense;$budgetLeft;${(consumption * 100).round()}%');
    return b.toString();
  }

  String statsCsv() {
    final s = stats(StatsPeriod.month);
    final b = StringBuffer('indicateur;valeur\n')
      ..writeln('revenus_fcfa;$income')
      ..writeln('depenses_fcfa;$expense')
      ..writeln('solde_fcfa;$balance')
      ..writeln('taux_consommation;${(consumption * 100).round()}%');
    for (final sl in s.slices) {
      b.writeln('part_${sl.name};${(sl.ratio * 100).round()}%');
    }
    return b.toString();
  }
}

/// Makes [AppState] available to the widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Read without subscribing (for callbacks).
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
