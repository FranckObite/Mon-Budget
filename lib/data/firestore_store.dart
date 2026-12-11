import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:flutter/foundation.dart' hide Category;

import '../app/format.dart';
import 'app_state.dart';
import 'catalog.dart';
import 'models.dart';

/// Firestore storage of one account, under `users/{uid}`:
///
/// * `users/{uid}`: profile and `settings` map;
/// * `transactions/{id}`: operations (loaded from 1 January of last year, enough
///   for every comparison the statistics make);
/// * `plans/{yyyy-mm}`: monthly budget;
/// * `goals/{id}`: savings goals;
/// * `categories/{id}`: personal categories;
/// * `subcategories` (field of `users/{uid}`): the subcategories, as one list.
///
/// Amounts are stored in units of the account's currency (`settings.currency`),
/// e.g. 12500 for 12 500 FCFA or 12.5 for 12,50 €, and kept in memory as whole
/// [Money] units.
///
/// Firestore keeps a local cache: the app reads and writes offline, and a
/// write stays "pending" (`hasPendingWrites`) until the server confirms it.
class FirestoreStore implements RemoteStore {
  FirestoreStore({required this.uid, required this.name, this.email, FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  final String uid;
  final String name;
  final String? email;
  final FirebaseFirestore _db;
  final _subs = <StreamSubscription<Object?>>[];

  DocumentReference<Map<String, dynamic>> get _user => _db.collection('users').doc(uid);
  CollectionReference<Map<String, dynamic>> get _txs => _user.collection('transactions');
  CollectionReference<Map<String, dynamic>> get _plans => _user.collection('plans');
  CollectionReference<Map<String, dynamic>> get _goals => _user.collection('goals');
  CollectionReference<Map<String, dynamic>> get _categories => _user.collection('categories');

  @override
  void start(RemoteListener l) {
    _run(_user.set({'name': name, 'email': email, 'lastSeen': FieldValue.serverTimestamp()}, SetOptions(merge: true)));

    final since = DateTime(DateTime.now().year - 1);
    _subs
      ..add(
        _txs
            .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
            .snapshots(includeMetadataChanges: true)
            .listen((q) => l.onTransactions([for (final d in q.docs) ?_tx(d)], fromServer: !q.metadata.isFromCache), onError: _log),
      )
      ..add(_plans.snapshots().listen((q) => l.onPlans({for (final d in q.docs) d.id: _plan(d.data())}), onError: _log))
      ..add(_goals.orderBy('createdAt').snapshots().listen((q) => l.onGoals([for (final d in q.docs) _goal(d)]), onError: _log))
      ..add(_categories.snapshots().listen((q) => l.onCategories(_categoriesOf(q.docs)), onError: _log))
      ..add(
        _user.snapshots().listen((d) {
          l.onSettings((d.data()?['settings'] as Map?)?.cast<String, Object?>());
          l.onSubcategories([for (final m in (d.data()?['subcategories'] as List?) ?? const []) ?Subcategory.fromMap(m)]);
        }, onError: _log),
      );
  }

  @override
  Future<void> dispose() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
  }

  @override
  String newId() => _txs.doc().id;

  @override
  void putTransaction(Transaction t) => _run(_txs.doc(t.id).set(_txData(t)));

  @override
  void putPlan(String key, MonthPlan plan) => _run(_plans.doc(key).set({'global': _out(plan.global), 'caps': plan.caps.map((k, v) => MapEntry(k, _out(v)))}));

  @override
  void putGoal(SavingsGoal g) => _run(
    _goals.doc(g.id).set({
      'name': g.name,
      'target': _out(g.target),
      'saved': _out(g.saved),
      'style': g.style,
      'monthly': g.monthly == null ? null : _out(g.monthly!),
      'deadline': g.deadline == null ? null : Timestamp.fromDate(g.deadline!),
      'createdAt': FieldValue.serverTimestamp(),
    }),
  );

  @override
  void updateGoal(SavingsGoal g) => _run(
    _goals.doc(g.id).set({
      'name': g.name,
      'target': _out(g.target),
      'saved': _out(g.saved),
      'style': g.style,
      'monthly': g.monthly == null ? null : _out(g.monthly!),
      'deadline': g.deadline == null ? null : Timestamp.fromDate(g.deadline!),
    }, SetOptions(merge: true)),
  );

  @override
  void deleteGoal(SavingsGoal g) => _run(_goals.doc(g.id).delete());

  @override
  void deleteTransaction(Transaction t, {SavingsGoal? goal}) {
    final batch = _db.batch()..delete(_txs.doc(t.id));
    if (goal != null) batch.set(_goals.doc(goal.id), {'saved': _out(goal.saved)}, SetOptions(merge: true));
    _run(batch.commit());
  }

  @override
  void putCategory(Category c, {bool isNew = false}) => _run(
    _categories.doc(c.id).set({
      'name': c.name,
      'type': c.isExpense ? 'expense' : 'income',
      'icon': c.iconKey,
      'color': c.colorKey,
      'archived': c.archived,
      // Client time (not server time) so a new category sorts right away, even offline.
      if (isNew) 'createdAt': Timestamp.now(),
    }, SetOptions(merge: true)),
  );

  /// Kept as one list in the account document (a few short entries).
  @override
  void putSubcategories(List<Subcategory> subcategories) => _run(_user.set({'subcategories': [for (final x in subcategories) x.toMap()]}, SetOptions(merge: true)));

  @override
  void contribute(SavingsGoal goal, int amount, Transaction t) {
    final batch = _db.batch()
      ..update(_goals.doc(goal.id), {'saved': FieldValue.increment(_out(amount))})
      ..set(_txs.doc(t.id), _txData(t));
    _run(batch.commit());
  }

  @override
  void putSettings(Map<String, Object?> settings) => _run(_user.set({'settings': settings}, SetOptions(merge: true)));

  @override
  Future<void> sync() async {
    await _db.enableNetwork();
    await _db.waitForPendingWrites();
  }

  // ---- Mapping -----------------------------------------------------------

  Map<String, Object?> _txData(Transaction t) => {
    'label': t.label,
    'categoryId': t.categoryId,
    'amount': _out(t.amount),
    'type': t.isExpense ? 'expense' : 'income',
    'date': Timestamp.fromDate(t.date),
    'hasTime': t.hasTime,
    'note': t.note,
    if (t.goalId != null) 'goalId': t.goalId,
    'subcategoryId': t.subcategoryId,
    'createdAt': FieldValue.serverTimestamp(),
  };

  /// Skips malformed documents rather than breaking the whole list.
  static Transaction? _tx(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    if (m == null || m['date'] is! Timestamp || m['amount'] is! num) return null;
    return Transaction(
      id: d.id,
      label: m['label'] as String? ?? '',
      categoryId: m['categoryId'] as String? ?? 'autre',
      amount: _in(m['amount'] as num),
      type: m['type'] == 'income' ? TxType.income : TxType.expense,
      date: (m['date'] as Timestamp).toDate(),
      hasTime: m['hasTime'] as bool? ?? true,
      note: m['note'] as String? ?? '',
      pendingSync: d.metadata.hasPendingWrites,
      goalId: m['goalId'] as String?,
      subcategoryId: m['subcategoryId'] as String?,
    );
  }

  static MonthPlan _plan(Map<String, dynamic> m) =>
      MonthPlan(global: _in(m['global'] as num? ?? 0), caps: {for (final e in ((m['caps'] as Map?) ?? const {}).entries) e.key as String: _in(e.value as num)});

  static List<Category> _categoriesOf(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs) {
    final sorted = [...docs]..sort((a, b) => ((a.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0).compareTo((b.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0));
    return [
      for (final d in sorted)
        if ((d.data()['name'] as String? ?? '').trim().isNotEmpty)
          Catalog.customCategory(
            id: d.id,
            name: (d.data()['name'] as String).trim(),
            type: d.data()['type'] == 'income' ? TxType.income : TxType.expense,
            icon: d.data()['icon'] as String? ?? 'money',
            color: d.data()['color'] as String? ?? 'slate',
            archived: d.data()['archived'] as bool? ?? false,
          ),
    ];
  }

  static SavingsGoal _goal(DocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data()!;
    return SavingsGoal(
      id: d.id,
      name: m['name'] as String? ?? '',
      target: _in(m['target'] as num? ?? 0),
      saved: _in(m['saved'] as num? ?? 0),
      style: m['style'] as String? ?? 'secu',
      monthly: m['monthly'] is num ? _in(m['monthly'] as num) : null,
      deadline: (m['deadline'] as Timestamp?)?.toDate(),
    );
  }

  static num _out(int v) => Money.toMajor(v);
  static int _in(num v) => Money.fromMajor(v);

  /// Writes resolve only once the server confirms: never await them in the UI.
  static void _run(Future<void> write) => write.catchError(_log);

  static void _log(Object e) => debugPrint('Firestore: $e');
}
