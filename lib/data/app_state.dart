import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../app/format.dart';
import 'auth_service.dart';
import 'catalog.dart';
import 'demo_data.dart';
import 'models.dart';

enum BudgetLevel { ok, warn70, warn90, over, fixedPaid }

class CategoryBudget {
  const CategoryBudget(this.category, this.spent, this.cap);

  final Category category;
  final int spent;
  final int cap;

  /// Consumption of the cap; a category without a cap is never flagged.
  double get ratio => cap == 0 ? 0 : spent / cap;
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

/// Signed-in account shown in the header and profile.
class Account {
  const Account({required this.uid, required this.name, this.email});
  final String uid;
  final String name;
  final String? email;

  String get initial => name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();
  String get firstName => name.trim().split(RegExp(r'\s+')).first;
}

/// Receives the account's data from the remote store.
abstract interface class RemoteListener {
  void onTransactions(List<Transaction> txs, {required bool fromServer});
  void onPlans(Map<String, MonthPlan> plans);
  void onGoals(List<SavingsGoal> goals);
  void onCategories(List<Category> categories);
  void onSettings(Map<String, Object?>? settings);
}

/// Where an account's data is kept (Firestore in the app; nothing in demo mode).
///
/// Writes never wait for the network: the store applies them locally and
/// sends them as soon as a connection is available (spec 4, mode hors ligne).
abstract interface class RemoteStore {
  void start(RemoteListener listener);
  Future<void> dispose();
  String newId();
  void putTransaction(Transaction t);
  void putPlan(String key, MonthPlan plan);
  void putGoal(SavingsGoal goal);
  void putCategory(Category category, {bool isNew = false});
  void contribute(SavingsGoal goal, int amount, Transaction t);
  void putSettings(Map<String, Object?> settings);

  /// Resolves once every local write has reached the server.
  Future<void> sync();
}

/// Single source of truth for the app.
///
/// [AppState.demo] runs on the mockups' dataset (tests, previews).
/// [AppState.live] starts empty and is fed by a [RemoteStore] once an account
/// is bound with [bindAccount].
class AppState extends ChangeNotifier implements RemoteListener {
  AppState.demo()
    : isDemo = true,
      auth = null,
      account = const Account(uid: 'demo', name: 'Franck', email: 'franck@exemple.ci'),
      _txs = DemoData.novemberTransactions(),
      _plans = {MonthPlan.key(2026, 11): const MonthPlan(global: 450000, caps: DemoData.defaultCaps)},
      _goals = DemoData.goals(),
      _custom = [],
      lastSync = DemoData.now.subtract(const Duration(minutes: 2)),
      appLock = true;

  AppState.live({required this.auth}) : isDemo = false, _txs = [], _plans = {}, _goals = [], _custom = [];

  /// True on the mockups' dataset with its fixed clock.
  final bool isDemo;

  /// Authentication service (null in demo mode: any sign-in is accepted).
  final AuthService? auth;

  Account? account;
  RemoteStore? _remote;

  final List<Transaction> _txs;
  final Map<String, MonthPlan> _plans;
  final List<SavingsGoal> _goals;
  final List<Category> _custom;
  int _idSeq = 0;

  DateTime get now => isDemo ? DemoData.now : DateTime.now();
  int get year => now.year;
  int get month => now.month;

  // ---- Account & sync ----------------------------------------------------
  String get displayName => account?.firstName ?? '';
  String get initial => account?.initial ?? '?';

  /// Starts listening to [account]'s data. Re-binding the same account is a no-op.
  void bindAccount(Account a, RemoteStore store) {
    if (account?.uid == a.uid && _remote != null) {
      account = a;
      notifyListeners();
      return;
    }
    _remote?.dispose();
    _reset();
    account = a;
    _remote = store;
    store.start(this);
    notifyListeners();
  }

  /// Account details changed (e.g. name set after sign-up).
  void updateAccount(Account a) {
    if (account?.uid != a.uid) return;
    account = a;
    notifyListeners();
  }

  void unbindAccount() {
    _remote?.dispose();
    _remote = null;
    _reset();
    account = null;
    notifyListeners();
  }

  void _reset() {
    _txs.clear();
    _plans.clear();
    _goals.clear();
    _custom.clear();
    _settingsLoaded = false;
    hideAmounts = false;
    dailyReminder = true;
    monthEndReport = true;
    autoBackup = true;
    appLock = false;
    hideOnStart = false;
    repeatBudget = true;
    savingTipDismissed = false;
    _notificationsRead = false;
    lastSync = null;
    thresholds
      ..clear()
      ..addAll({70, 90, 100});
  }

  @override
  void notifyListeners() {
    _archiveCache = null;
    super.notifyListeners();
  }

  @override
  void onTransactions(List<Transaction> txs, {required bool fromServer}) {
    _txs
      ..clear()
      ..addAll(txs);
    if (fromServer && pendingCount == 0) lastSync = DateTime.now();
    notifyListeners();
  }

  @override
  void onPlans(Map<String, MonthPlan> plans) {
    _plans
      ..clear()
      ..addAll(plans);
    notifyListeners();
  }

  @override
  void onGoals(List<SavingsGoal> goals) {
    _goals
      ..clear()
      ..addAll(goals);
    notifyListeners();
  }

  @override
  void onCategories(List<Category> categories) {
    _custom
      ..clear()
      ..addAll(categories);
    notifyListeners();
  }

  @override
  void onSettings(Map<String, Object?>? m) {
    if (m != null) {
      bool b(String k, bool fallback) => m[k] is bool ? m[k]! as bool : fallback;
      dailyReminder = b('dailyReminder', dailyReminder);
      monthEndReport = b('monthEndReport', monthEndReport);
      autoBackup = b('autoBackup', autoBackup);
      appLock = b('appLock', appLock);
      hideOnStart = b('hideOnStart', hideOnStart);
      repeatBudget = b('repeatBudget', repeatBudget);
      savingTipDismissed = b('savingTipDismissed', savingTipDismissed);
      if (m['thresholds'] is List) {
        thresholds
          ..clear()
          ..addAll((m['thresholds']! as List).whereType<num>().map((n) => n.toInt()));
      }
    }
    if (!_settingsLoaded && hideOnStart) hideAmounts = true;
    _settingsLoaded = true;
    notifyListeners();
  }

  Map<String, Object?> get _settings => {
    'dailyReminder': dailyReminder,
    'monthEndReport': monthEndReport,
    'autoBackup': autoBackup,
    'appLock': appLock,
    'hideOnStart': hideOnStart,
    'repeatBudget': repeatBudget,
    'savingTipDismissed': savingTipDismissed,
    'thresholds': thresholds.toList()..sort(),
  };

  // ---- Preferences -------------------------------------------------------
  bool hideAmounts = false;
  bool dailyReminder = true;
  bool monthEndReport = true;
  bool autoBackup = true;
  bool appLock = false;
  bool hideOnStart = false;
  bool repeatBudget = true;
  bool savingTipDismissed = false;
  bool _notificationsRead = false;
  bool _settingsLoaded = false;

  /// Last time every local change was confirmed by the server (null: not yet).
  DateTime? lastSync;
  final Set<int> thresholds = {70, 90, 100};

  void toggleHide() => _set(() => hideAmounts = !hideAmounts);
  void setDailyReminder(bool v) => _setPref(() => dailyReminder = v);
  void setMonthEndReport(bool v) => _setPref(() => monthEndReport = v);
  void setAutoBackup(bool v) => _setPref(() => autoBackup = v);
  void setAppLock(bool v) => _setPref(() => appLock = v);
  void setHideOnStart(bool v) => _setPref(() => hideOnStart = v);
  void toggleThreshold(int t) => _setPref(() => thresholds.contains(t) ? thresholds.remove(t) : thresholds.add(t));
  void markNotificationsRead() => _set(() => _notificationsRead = true);
  void dismissSavingTip() => _setPref(() => savingTipDismissed = true);

  void _set(VoidCallback f) {
    f();
    notifyListeners();
  }

  /// Changes a synced preference.
  void _setPref(VoidCallback f) {
    _set(f);
    _remote?.putSettings(_settings);
  }

  /// Masks an amount string when the eye toggle is on.
  String mask(String s) => hideAmounts ? '••••' : s;

  // ---- Categories --------------------------------------------------------
  // Base catalog + the account's personal categories. Personal ones are listed
  // before the catch-all « Autres dépenses / Autres recettes ».
  List<Category> _merge(List<Category> base, TxType type, {required bool withArchived}) => [
    ...base.take(base.length - 1),
    ..._custom.where((c) => c.type == type && (withArchived || !c.archived)),
    base.last,
  ];

  /// Categories offered when adding an operation or setting a budget.
  List<Category> get expenseCategories => _merge(Catalog.expenseCategories, TxType.expense, withArchived: false);
  List<Category> get incomeCategories => _merge(Catalog.incomeCategories, TxType.income, withArchived: false);

  /// Every expense category, archived personal ones included (history, stats).
  List<Category> get _allExpense => _merge(Catalog.expenseCategories, TxType.expense, withArchived: true);

  /// The account's personal categories, active first then archived.
  List<Category> get customCategories => [..._custom.where((c) => !c.archived), ..._custom.where((c) => c.archived)];

  int get activeCustomCount => _custom.where((c) => !c.archived).length;

  Category category(String id) =>
      [...Catalog.expenseCategories, ...Catalog.incomeCategories, ..._custom].firstWhere((c) => c.id == id, orElse: () => Catalog.expenseCategories.last);

  /// Number of operations filed under [id] (all loaded history).
  int usesOf(String id) => _txs.where((t) => t.categoryId == id).length;

  /// Why [name] can't be used for a [type] category, or null if it can.
  /// [renaming] is the id of the category being renamed (it doesn't clash with
  /// itself and doesn't count against the limit).
  String? categoryNameProblem(String name, TxType type, {String? renaming}) {
    final n = name.trim().toLowerCase();
    if (n.isEmpty) return 'Donnez un nom à la catégorie.';
    if (n.length > 24) return 'Nom trop long : 24 caractères au maximum.';
    final base = type == TxType.expense ? Catalog.expenseCategories : Catalog.incomeCategories;
    final taken = [...base, ..._custom.where((c) => c.type == type && !c.archived && c.id != renaming)].any((c) => c.name.toLowerCase() == n || c.shortLabel.toLowerCase() == n);
    if (taken) return 'Cette catégorie existe déjà.';
    if (renaming == null && activeCustomCount >= Catalog.maxCustomCategories) return 'Vous avez atteint ${Catalog.maxCustomCategories} catégories personnelles. Archivez-en une d’abord.';
    return null;
  }

  /// Creates a personal category; returns null if [categoryNameProblem] objects.
  Category? addCategory({required String name, required TxType type, required String icon, required String color}) {
    if (categoryNameProblem(name, type) != null) return null;
    final c = Catalog.customCategory(id: _newId(), name: name.trim(), type: type, icon: icon, color: color);
    _custom.add(c);
    notifyListeners();
    _remote?.putCategory(c, isNew: true);
    return c;
  }

  /// Renames a personal category and/or changes its look. Its operations,
  /// caps and stats follow (they refer to the category by id, not by name).
  /// Returns null if [categoryNameProblem] objects to the new name.
  Category? updateCategory(String id, {required String name, required String icon, required String color}) {
    final i = _custom.indexWhere((c) => c.id == id);
    if (i < 0) return null;
    final c = _custom[i];
    if (categoryNameProblem(name, c.type, renaming: id) != null) return null;
    final updated = Catalog.customCategory(id: id, name: name.trim(), type: c.type, icon: icon, color: color, archived: c.archived);
    _custom[i] = updated;
    notifyListeners();
    _remote?.putCategory(updated);
    return updated;
  }

  /// Hides a personal category from the pickers. Its operations stay in the
  /// history; its cap is removed from the current month's budget.
  void archiveCategory(String id) => _setArchived(id, true);

  void restoreCategory(String id) => _setArchived(id, false);

  void _setArchived(String id, bool archived) {
    final i = _custom.indexWhere((c) => c.id == id);
    if (i < 0) return;
    final c = _custom[i];
    final updated = Catalog.customCategory(id: c.id, name: c.name, type: c.type, icon: c.iconKey ?? 'money', color: c.colorKey ?? 'slate', archived: archived);
    _custom[i] = updated;
    if (archived) {
      final key = MonthPlan.key(year, month);
      final plan = planFor(year, month);
      if (plan != null && plan.caps.containsKey(id)) {
        final p = MonthPlan(global: plan.global, caps: Map.of(plan.caps)..remove(id));
        _plans[key] = p;
        _remote?.putPlan(key, p);
      }
    }
    notifyListeners();
    _remote?.putCategory(updated);
  }

  // ---- Transactions ------------------------------------------------------
  List<Transaction> get allTransactions => List.unmodifiable(_txs..sort((a, b) => b.date.compareTo(a.date)));

  List<Transaction> monthTransactions([int? y, int? m]) => allTransactions.where((t) => t.date.year == (y ?? year) && t.date.month == (m ?? month)).toList();

  int get pendingCount => _txs.where((t) => t.pendingSync).length;

  String _newId() => _remote?.newId() ?? 'local-${_idSeq++}';

  void addTransaction({required TxType type, required String categoryId, required int amount, required DateTime date, required bool hasTime, String note = ''}) {
    final cat = category(categoryId);
    final t = Transaction(
      id: _newId(),
      label: note.trim().isEmpty ? cat.name : note.trim(),
      categoryId: categoryId,
      amount: amount,
      type: type,
      date: date,
      hasTime: hasTime,
      note: note.trim(),
      pendingSync: true,
    );
    _txs.add(t);
    _notificationsRead = false;
    notifyListeners();
    _remote?.putTransaction(t);
  }

  Future<void> syncNow() async {
    final remote = _remote;
    if (remote == null) {
      for (final t in _txs) {
        t.pendingSync = false;
      }
      lastSync = now;
      notifyListeners();
      return;
    }
    await remote.sync();
    lastSync = DateTime.now();
    notifyListeners();
  }

  int _expenseBetween(DateTime from, DateTime to, [String? categoryId]) =>
      _txs.where((t) => t.isExpense && !t.date.isBefore(from) && t.date.isBefore(to) && (categoryId == null || t.categoryId == categoryId)).fold(0, (a, t) => a + t.amount);

  // ---- Month totals ------------------------------------------------------
  int get income => monthTransactions().where((t) => !t.isExpense).fold(0, (a, t) => a + t.amount);
  int get expense => monthTransactions().where((t) => t.isExpense).fold(0, (a, t) => a + t.amount);
  int get balance => income - expense;

  /// Budget of a month: its own plan, or the latest earlier one when budgets are carried over.
  MonthPlan? planFor(int y, int m) {
    final k = MonthPlan.key(y, m);
    final own = _plans[k];
    if (own != null || !repeatBudget) return own;
    final earlier = _plans.keys.where((x) => x.compareTo(k) < 0).toList()..sort();
    return earlier.isEmpty ? null : _plans[earlier.last];
  }

  MonthPlan? get _plan => planFor(year, month);
  bool get hasBudget => globalBudget > 0;
  int get globalBudget => _plan?.global ?? 0;
  int get budgetLeft => globalBudget - expense;
  double get consumption => globalBudget == 0 ? 0 : expense / globalBudget;
  int get daysLeft => daysInMonth(year, month) - now.day;
  double get monthElapsed => now.day / daysInMonth(year, month);
  int get perDay => daysLeft <= 0 ? math.max(0, budgetLeft) : (math.max(0, budgetLeft) / daysLeft / 100).round() * 100;

  int spentIn(String categoryId, [int? y, int? m]) => monthTransactions(y, m).where((t) => t.isExpense && t.categoryId == categoryId).fold(0, (a, t) => a + t.amount);

  Map<String, int> get caps => Map.unmodifiable(_plan?.caps ?? const <String, int>{});

  List<CategoryBudget> get budgets => [
    for (final c in _allExpense)
      if (!c.archived || spentIn(c.id) > 0 || (caps[c.id] ?? 0) > 0) CategoryBudget(c, spentIn(c.id), caps[c.id] ?? 0),
  ];

  List<CategoryBudget> archivedBudgets(ArchivedMonth a) => [
    for (final c in _allExpense)
      if (!c.custom || (a.spentByCategory[c.id] ?? 0) > 0 || (a.caps[c.id] ?? 0) > 0) CategoryBudget(c, a.spentByCategory[c.id] ?? 0, a.caps[c.id] ?? 0),
  ];

  /// Categories past a threshold, most severe first.
  List<CategoryBudget> get watched {
    final list = budgets.where((b) => b.needsAttention).toList()..sort((a, b) => b.ratio.compareTo(a.ratio));
    return list;
  }

  void saveBudget({required int global, required Map<String, int> caps, required bool repeat}) {
    final key = MonthPlan.key(year, month);
    final plan = MonthPlan(global: global, caps: Map.of(caps));
    _plans[key] = plan;
    repeatBudget = repeat;
    notifyListeners();
    _remote
      ?..putPlan(key, plan)
      ..putSettings(_settings);
  }

  // ---- Archives ----------------------------------------------------------
  List<ArchivedMonth>? _archiveCache;

  /// Closed months, oldest first.
  List<ArchivedMonth> get _archivesAsc => isDemo ? DemoData.archives : _archiveCache ??= _computeArchives();

  List<ArchivedMonth> _computeArchives() {
    final current = DateTime(year, month);
    final income = <DateTime, Map<String, int>>{};
    final spent = <DateTime, Map<String, int>>{};
    for (final t in _txs) {
      final m = DateTime(t.date.year, t.date.month);
      if (!m.isBefore(current)) continue;
      final bucket = (t.isExpense ? spent : income).putIfAbsent(m, () => {});
      bucket[t.categoryId] = (bucket[t.categoryId] ?? 0) + t.amount;
      (t.isExpense ? income : spent).putIfAbsent(m, () => {});
    }
    final months = income.keys.toList()..sort();
    return [for (final m in months) ArchivedMonth(year: m.year, month: m.month, incomeByCategory: income[m]!, spentByCategory: spent[m]!, caps: planFor(m.year, m.month)?.caps ?? const {})];
  }

  /// Closed months, most recent first.
  List<ArchivedMonth> get archives => _archivesAsc.reversed.toList();

  ArchivedMonth? archive(int y, int m) {
    for (final a in _archivesAsc) {
      if (a.year == y && a.month == m) return a;
    }
    return null;
  }

  /// Most recent closed month with activity (null for a brand-new account).
  ArchivedMonth? get lastClosedMonth => _archivesAsc.isEmpty ? null : _archivesAsc.last;

  // ---- Savings -----------------------------------------------------------
  List<SavingsGoal> get goals => List.unmodifiable(_goals);
  int get totalSaved => _goals.fold(0, (a, g) => a + g.saved);
  int get savedThisMonth => spentIn('epargne');

  void addGoal({required String name, required int target, required String style, int? monthly, DateTime? deadline}) {
    final g = SavingsGoal(id: _newId(), name: name.trim(), target: target, saved: 0, style: style, monthly: monthly, deadline: deadline);
    _goals.add(g);
    notifyListeners();
    _remote?.putGoal(g);
  }

  void contribute(SavingsGoal goal, int amount) {
    goal.saved += amount;
    final t = Transaction(id: _newId(), label: 'Versement · ${goal.name}', categoryId: 'epargne', amount: amount, type: TxType.expense, date: now, pendingSync: true);
    _txs.add(t);
    notifyListeners();
    _remote?.contribute(goal, amount, t);
  }

  // ---- Notifications (spec 3.6) -----------------------------------------
  List<AppNotification> get notifications => isDemo ? _demoNotifications() : _liveNotifications();

  List<AppNotification> _demoNotifications() {
    final list = <AppNotification>[];
    for (final b in watched) {
      final name = b.category.name;
      final daysTxt = '$daysLeft jours';
      switch (b.level) {
        case BudgetLevel.over when thresholds.contains(100):
          list.add(
            AppNotification(
              title: '$name : budget dépassé (100 %)',
              body: '${fmt(b.spent)} / ${fmt(b.cap)} FCFA · dépassement de ${fcfa(-b.left)}',
              time: '20:12',
              level: AlertLevel.over,
              group: 'Aujourd’hui',
              unread: !_notificationsRead,
              target: '/budgets',
            ),
          );
        case BudgetLevel.warn90 when thresholds.contains(90):
          list.add(
            AppNotification(
              title: '$name : 90 % atteint',
              body: 'Il reste ${fcfa(b.left)} pour $daysTxt',
              time: '09:40',
              level: AlertLevel.warn90,
              group: 'Aujourd’hui',
              unread: !_notificationsRead,
              target: '/budgets',
            ),
          );
        case BudgetLevel.warn70 when thresholds.contains(70):
          list.add(
            AppNotification(
              title: '$name : 70 % atteint',
              body: 'Il reste ${fcfa(b.left)} pour $daysTxt, soit ${fcfa((b.left / math.max(1, daysLeft) / 10).round() * 10)}/jour',
              time: '12:05',
              level: AlertLevel.warn70,
              group: 'Hier',
              unread: false,
              target: '/budgets',
            ),
          );
        default:
          break;
      }
    }
    if (dailyReminder) {
      list.add(
        AppNotification(
          title: 'Rappel : vos opérations du jour',
          body: 'Avez-vous noté vos dépenses ? Cela prend 10 secondes.',
          time: '20:00',
          level: AlertLevel.reminder,
          group: 'Hier',
          unread: !_notificationsRead,
          target: '/ajout',
        ),
      );
    }
    final a = lastClosedMonth;
    if (monthEndReport && a != null) {
      list.add(
        AppNotification(
          title: 'Votre bilan ${_ofMonth(a.month)} est prêt',
          body: 'Solde du mois ${fcfaSigned(a.balance)} · ${a.respectedCount} budgets sur ${a.cappedCount} respectés',
          time: '08:00',
          level: AlertLevel.report,
          group: '${dayNames[DateTime(year, month, 1).weekday - 1]} 1er ${monthNames[month - 1]}',
          unread: false,
          target: '/bilan',
        ),
      );
    }
    return list;
  }

  String _groupLabel(DateTime d) {
    final day = dayOnly(d);
    final today = dayOnly(now);
    if (day == today) return 'Aujourd’hui';
    if (day == today.subtract(const Duration(days: 1))) return 'Hier';
    return '${dayNames[d.weekday - 1]} ${d.day == 1 ? '1er' : d.day} ${monthNames[d.month - 1]}';
  }

  /// Alerts dated from the operation that crossed each threshold.
  List<AppNotification> _liveNotifications() {
    final items = <(DateTime, AppNotification)>[];
    final today = dayOnly(now);
    for (final b in watched) {
      final threshold = switch (b.level) {
        BudgetLevel.over => 100,
        BudgetLevel.warn90 => 90,
        BudgetLevel.warn70 => 70,
        _ => 0,
      };
      if (!thresholds.contains(threshold)) continue;
      final last = monthTransactions().where((t) => t.isExpense && t.categoryId == b.category.id).firstOrNull;
      final at = last?.date ?? now;
      final unread = !_notificationsRead && !dayOnly(at).isBefore(today.subtract(const Duration(days: 1)));
      final name = b.category.name;
      final n = switch (threshold) {
        100 => AppNotification(
          title: '$name : budget dépassé (100 %)',
          body: '${fmt(b.spent)} / ${fmt(b.cap)} FCFA · dépassement de ${fcfa(-b.left)}',
          time: hhmm(at),
          level: AlertLevel.over,
          group: _groupLabel(at),
          unread: unread,
          target: '/budgets',
        ),
        90 => AppNotification(
          title: '$name : 90 % atteint',
          body: 'Il reste ${fcfa(b.left)} pour $daysLeft jours',
          time: hhmm(at),
          level: AlertLevel.warn90,
          group: _groupLabel(at),
          unread: unread,
          target: '/budgets',
        ),
        _ => AppNotification(
          title: '$name : 70 % atteint',
          body: 'Il reste ${fcfa(b.left)} pour $daysLeft jours, soit ${fcfa((b.left / math.max(1, daysLeft) / 10).round() * 10)}/jour',
          time: hhmm(at),
          level: AlertLevel.warn70,
          group: _groupLabel(at),
          unread: unread,
          target: '/budgets',
        ),
      };
      items.add((at, n));
    }
    if (dailyReminder) {
      final at = DateTime(now.year, now.month, now.day, 20).isAfter(now) ? DateTime(now.year, now.month, now.day - 1, 20) : DateTime(now.year, now.month, now.day, 20);
      items.add((
        at,
        AppNotification(
          title: 'Rappel : vos opérations du jour',
          body: 'Avez-vous noté vos dépenses ? Cela prend 10 secondes.',
          time: '20:00',
          level: AlertLevel.reminder,
          group: _groupLabel(at),
          unread: false,
          target: '/ajout',
        ),
      ));
    }
    final a = lastClosedMonth;
    final previous = DateTime(year, month - 1);
    if (monthEndReport && a != null && a.year == previous.year && a.month == previous.month) {
      final at = DateTime(year, month, 1, 8);
      items.add((
        at,
        AppNotification(
          title: 'Votre bilan ${_ofMonth(a.month)} est prêt',
          body: 'Solde du mois ${fcfaSigned(a.balance)} · ${a.respectedCount} budgets sur ${a.cappedCount} respectés',
          time: '08:00',
          level: AlertLevel.report,
          group: _groupLabel(at),
          unread: false,
          target: '/bilan',
        ),
      ));
    }
    items.sort((x, y) => y.$1.compareTo(x.$1));
    return [for (final i in items) i.$2];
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
    return [for (final e in top) Slice(_shortName(e.key), e.value / total), if (rest > 0) Slice('Autres', rest / total)];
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

  List<OverItem> _currentOvers() => [for (final b in watched) OverItem(b.category.name, b.level == BudgetLevel.over ? 'Dépassé de ${fcfa(-b.left)}' : 'Reste ${fcfa(b.left)}', pct(b.ratio), b.level)];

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
    final prevWeek = isDemo ? DemoData.previousWeekSpent : _expenseBetween(first.subtract(const Duration(days: 7)), first);
    final topCat = byCat.entries.isEmpty ? null : (byCat.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first;
    return StatsData(
      caption: caption,
      total: total,
      delta: _delta(total, prevWeek, 'vs sem. préc.'),
      deltaUp: total > prevWeek,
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

  /// Expenses of a whole month (the current one so far).
  int _monthSpent(int y, int m) {
    if (y == year && m == month) return expense;
    return archive(y, m)?.spent ?? (isDemo ? DemoData.olderMonthlyExpenses[m] ?? 0 : 0);
  }

  /// End (exclusive) of the same day-of-month as today, in another month.
  DateTime _sameDayEnd(int y, int m) => DateTime(y, m, math.min(now.day, daysInMonth(DateTime(y, m).year, DateTime(y, m).month)) + 1);

  StatsData _monthStats() {
    final byCat = {for (final c in _allExpense) c.id: spentIn(c.id)};
    final bars = <ChartBar>[];
    for (var k = 5; k >= 0; k--) {
      final m = DateTime(year, month - k, 1);
      bars.add(ChartBar(monthShort[m.month - 1], _monthSpent(m.year, m.month)));
    }
    final prevStart = DateTime(year, month - 1, 1);
    final prevSameDay = _sameDayEnd(year, month - 1);
    final lastMonthSameDate = isDemo ? DemoData.lastMonthSameDateSpent : _expenseBetween(prevStart, prevSameDay);
    final lastMonthTransport = isDemo ? DemoData.lastMonthSameDateTransport : _expenseBetween(prevStart, prevSameDay, 'transport');
    final overs = _currentOvers();
    final over = watched.where((b) => b.level == BudgetLevel.over).toList();
    final transport = spentIn('transport');
    final transportDelta = lastMonthTransport == 0 ? 0 : ((1 - transport / lastMonthTransport) * 100).round();
    final first = over.isEmpty ? 'Tous vos budgets sont respectés à ce jour.' : '${over.first.category.name} dépasse déjà son budget de ${fcfa(-over.first.left)}.';
    final second = transportDelta > 0 ? ' Bonne nouvelle : Transport est $transportDelta % en dessous ${_ofMonth(DateTime(year, month - 1).month)} à la même date.' : '';
    return StatsData(
      caption: 'Dépenses ${_ofMonth(month)} (en cours)',
      total: expense,
      delta: _delta(expense, lastMonthSameDate, 'vs le ${now.day} ${monthAbbr[DateTime(year, month - 1).month - 1]}'),
      deltaUp: expense > lastMonthSameDate,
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
    final quarterCount = (month - 1) ~/ 3 + 1;
    final quarters = [
      for (var q = 0; q < quarterCount; q++)
        isDemo && q < DemoData.firstHalfQuarters.length ? DemoData.firstHalfQuarters[q] : [for (var m = q * 3 + 1; m <= math.min(q * 3 + 3, month); m++) _monthSpent(year, m)].fold(0, (a, b) => a + b),
    ];
    final total = quarters.fold(0, (a, b) => a + b);
    final yearArchives = _archivesAsc.where((a) => a.year == year).toList();
    final Map<String, int> byCat;
    final int inc;
    if (isDemo) {
      byCat = Map.of(DemoData.firstHalfSpentByCategory);
      for (final a in yearArchives) {
        a.spentByCategory.forEach((k, v) => byCat[k] = (byCat[k] ?? 0) + v);
      }
      for (final c in _allExpense) {
        byCat[c.id] = (byCat[c.id] ?? 0) + spentIn(c.id);
      }
      inc = DemoData.firstHalfIncome + yearArchives.fold<int>(0, (a, m) => a + m.income) + income;
    } else {
      byCat = {};
      var sum = 0;
      for (final t in _txs.where((t) => t.date.year == year && !t.date.isAfter(now))) {
        if (t.isExpense) {
          byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount;
        } else {
          sum += t.amount;
        }
      }
      inc = sum;
    }
    final lastYear = isDemo ? DemoData.lastYearSameDateSpent : _expenseBetween(DateTime(year - 1), _sameDayEnd(year - 1, month));
    final overCount = <String, List<int>>{};
    for (final a in yearArchives) {
      for (final id in a.overCategories) {
        (overCount[id] ??= []).add(a.month);
      }
    }
    for (final b in watched.where((b) => b.level == BudgetLevel.over)) {
      (overCount[b.category.id] ??= []).add(month);
    }
    final overs = (overCount.entries.toList()..sort((a, b) => b.value.length.compareTo(a.value.length)))
        .map(
          (e) =>
              OverItem(category(e.key).name, 'Dépassé en ${e.value.map((m) => monthNames[m - 1]).join(', ')}', '${e.value.length} mois', e.value.length >= 2 ? BudgetLevel.over : BudgetLevel.warn90),
        )
        .toList();
    final String insight;
    if (total == 0) {
      insight = 'Aucune dépense enregistrée cette année pour l’instant.';
    } else if (yearArchives.isEmpty) {
      insight = 'Premier mois de suivi : le bilan annuel s’enrichira à chaque mois clôturé.';
    } else {
      final peak = yearArchives.reduce((a, b) => a.spent >= b.spent ? a : b);
      insight =
          'Votre mois le plus dépensier a été ${monthNames[peak.month - 1]} (${fcfa(peak.spent)}). '
          'Un objectif d’épargne dédié lisserait ce pic l’an prochain.';
    }
    return StatsData(
      caption: 'Dépenses $year (à date)',
      total: total,
      delta: _delta(total, lastYear, 'vs ${year - 1}'),
      deltaUp: total > lastYear,
      chartNote: 'Évolution par trimestre',
      bars: [for (var i = 0; i < quarters.length; i++) ChartBar('T${i + 1}', quarters[i])],
      income: inc,
      expense: total,
      slices: _slices(byCat),
      overs: overs,
      insight: insight,
    );
  }

  // ---- Export (spec 3.7) -------------------------------------------------
  String transactionsCsv() {
    final b = StringBuffer('date;heure;type;categorie;libelle;montant_fcfa;note\n');
    for (final t in monthTransactions().reversed) {
      final d = t.date;
      b.writeln(
        [
          '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
          t.hasTime ? hhmm(d) : '',
          t.isExpense ? 'depense' : 'revenu',
          category(t.categoryId).name,
          t.label.replaceAll(';', ','),
          t.signed,
          t.note.replaceAll(';', ','),
        ].join(';'),
      );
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
