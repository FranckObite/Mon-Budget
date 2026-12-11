import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import '../widgets/category_sheet.dart';
import '../widgets/common.dart';
import '../widgets/subcategory_sheet.dart';
import 'epargne_screen.dart';

/// 2 · Nouvelle opération — saisie rapide, fonctionne hors connexion.
class AjoutScreen extends StatefulWidget {
  const AjoutScreen({super.key, this.initialType = TxType.expense, this.initialCategory, this.editing});

  /// Category selected on opening (tap on a budget line); still changeable.
  final String? initialCategory;

  /// Tab shown on opening: the home cards open it on Revenu or Dépense.
  final TxType initialType;

  /// Operation being corrected (null for a new one): the form opens filled in.
  final Transaction? editing;

  @override
  State<AjoutScreen> createState() => _AjoutScreenState();
}

enum _DateChoice { today, yesterday, other }

class _AjoutScreenState extends State<AjoutScreen> {
  late TxType _type = widget.editing?.type ?? widget.initialType;
  late String _amount = widget.editing == null ? '' : Money.toMajor(widget.editing!.amount).toString();
  late String _cat = widget.editing?.categoryId ?? widget.initialCategory ?? (_type == TxType.expense ? 'alim' : 'salaire');
  _DateChoice _date = _DateChoice.today;
  DateTime? _otherDate;

  /// Savings goal the money goes to (optional, only for the Épargne category).
  String? _goalId;

  /// Optional subcategory of the chosen category.
  late String? _subId = widget.editing?.subcategoryId;

  void _chooseCategory(String id) => setState(() {
    if (id != _cat) _subId = null;
    _cat = id;
  });

  /// Opens the « Nouvelle sous-catégorie » dialog; the new one is then selected.
  Future<void> _createSub(AppState s) async {
    final x = await showSubcategoryNameDialog(context, s.category(_cat));
    if (x != null && mounted) setState(() => _subId = x.id);
  }

  /// When correcting an operation, its date is kept unless the user changes it.
  bool _dateTouched = false;
  late final _note = TextEditingController(text: _initialNote());

  /// The note of the corrected operation; its label when it only has one
  /// (older entries), unless that label is just the category name.
  String _initialNote() {
    final t = widget.editing;
    if (t == null) return '';
    if (t.note.isNotEmpty) return t.note;
    return t.label == AppScope.read(context).category(t.categoryId).name ? '' : t.label;
  }

  @override
  void initState() {
    super.initState();
    final t = widget.editing;
    if (t == null) return;
    final now = AppScope.read(context).now;
    final day = dayOnly(t.date);
    if (day == dayOnly(now)) {
      _date = _DateChoice.today;
    } else if (day == dayOnly(now).subtract(const Duration(days: 1))) {
      _date = _DateChoice.yesterday;
    } else {
      _date = _DateChoice.other;
      _otherDate = day;
    }
  }

  void _chooseDate(_DateChoice d) => setState(() {
    _date = d;
    _dateTouched = true;
  });

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _isExpense => _type == TxType.expense;

  /// Typed amount in currency units, with '.' as decimal point ("12.5").
  int get _value => _amount.isEmpty ? 0 : Money.fromMajor(double.parse(_amount.endsWith('.') ? '${_amount}0' : _amount));

  /// The typed amount as written: grouped thousands, and the decimals typed so far.
  String get _display {
    final parts = _amount.split('.');
    final whole = fmt(Money.fromMajor(int.tryParse(parts.first) ?? 0));
    return parts.length == 1 ? whole : '$whole$decimalSeparator${parts[1]}';
  }

  /// Keypad: digits, 'back', and '000' (currencies without decimals) or
  /// 'dec' (decimal point, limited to the currency's decimals).
  void _press(String k) {
    setState(() {
      var a = _amount;
      final dot = a.indexOf('.');
      if (k == 'back') {
        a = a.isEmpty ? a : a.substring(0, a.length - 1);
        if (a == '0') a = '';
      } else if (k == '000') {
        if (a.isNotEmpty) a += '000';
      } else if (k == 'dec') {
        if (dot < 0) a = a.isEmpty ? '0.' : '$a.';
      } else if (dot >= 0) {
        if (a.length - dot - 1 < AppFormat.currency.decimals) a += k;
      } else if (!(a.isEmpty && k == '0')) {
        a += k;
      }
      if (a.split('.').first.length <= 9) _amount = a;
    });
  }

  void _setType(TxType t) => setState(() {
    _type = t;
    _subId = null;
    _cat = t == TxType.expense ? 'alim' : 'salaire';
  });

  Future<void> _pickDate(AppState s) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _otherDate ?? s.now,
      firstDate: DateTime(s.year - 1, 1, 1),
      lastDate: s.now,
      helpText: context.l10n.txDateHelp,
      cancelText: context.l10n.cancel,
      confirmText: context.l10n.validate,
    );
    if (picked != null) {
      setState(() {
        _otherDate = picked;
        _date = _DateChoice.other;
        _dateTouched = true;
      });
    }
  }

  void _save(AppState s) {
    final today = dayOnly(s.now);
    final editing = widget.editing;
    final (date, hasTime) = editing != null && !_dateTouched
        ? (editing.date, editing.hasTime)
        : switch (_date) {
            _DateChoice.today => (s.now, true),
            _DateChoice.yesterday => (today.subtract(const Duration(days: 1)).add(const Duration(hours: 12)), false),
            _DateChoice.other => (_otherDate!.add(const Duration(hours: 12)), false),
          };
    if (editing != null) {
      s.updateTransaction(editing.id, type: _type, categoryId: _cat, amount: _value, date: date, hasTime: hasTime, note: _note.text, subcategoryId: _subId);
    } else {
      s.addTransaction(type: _type, categoryId: _cat, amount: _value, date: date, hasTime: hasTime, note: _note.text, goalId: _goal(s)?.id, subcategoryId: _subId);
    }
    final goal = editing == null ? _goal(s) : null;
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    Navigator.of(context).pop(true);
    final text = editing != null
        ? l.txUpdatedSnack
        : goal != null
        ? l.depositDoneSnack(money(_value), goal.name)
        : (_isExpense ? l.savedExpenseSnack(money(_value)) : l.savedIncomeSnack(money(_value)));
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  /// Whether the optional goal choice is offered: a new savings expense.
  bool _offersGoal(AppState s) => widget.editing == null && _isExpense && s.category(_cat).isSaving;

  /// The chosen goal, if the choice applies and the goal still exists.
  SavingsGoal? _goal(AppState s) => _offersGoal(s) && _goalId != null ? s.goal(_goalId!) : null;

  /// Opens the « Nouvel objectif » form; the new goal is then selected.
  Future<void> _createGoal(AppState s) async {
    final before = {for (final g in s.goals) g.id};
    await showNewGoalSheet(context);
    if (!mounted) return;
    final created = s.goals.where((g) => !before.contains(g.id)).firstOrNull;
    if (created != null) setState(() => _goalId = created.id);
  }

  (String, Color, Color) _hint(AppState s) {
    final l = context.l10n;
    const teal = (Color(0xFFE3F1EE), Color(0xFF145A68));
    const amber = (Color(0xFFFFF1DC), Color(0xFF7A3E05));
    const red = (Color(0xFFFDE8E4), Color(0xFF9B1C14));
    if (!_isExpense) return (l.hintIncome, AppColors.positiveBg, const Color(0xFF0B5E49));
    final b = s.budgets.firstWhere((b) => b.category.id == _cat);
    // When correcting an expense of this month, its old amount is already counted.
    final old = widget.editing;
    final counted = old != null && old.isExpense && old.categoryId == _cat && old.date.year == s.year && old.date.month == s.month ? old.amount : 0;
    final spent = b.spent - counted;
    final after = spent + _value;
    final left = b.cap - after;
    // Savings: the amount is a target, so the hint encourages instead of warning.
    if (b.category.isSaving && b.cap > 0) {
      return after >= b.cap ? (l.hintSavingDone, AppColors.positiveBg, const Color(0xFF0B5E49)) : (l.hintSavingLeft(money(b.cap - after)), teal.$1, teal.$2);
    }
    if (b.cap > 0 && spent >= b.cap) {
      final txt = spent > b.cap ? l.hintAlreadyOver(money(spent - b.cap)) : l.hintReached;
      return (txt, red.$1, red.$2);
    }
    if (after > b.cap) return (l.hintWillExceed(money(after - b.cap)), red.$1, red.$2);
    final ratio = b.cap == 0 ? 0 : after / b.cap;
    if (ratio >= 0.9) return (l.hintAlert90(money(left)), amber.$1, amber.$2);
    if (ratio >= 0.7) return (l.hintAlert70(money(left)), amber.$1, amber.$2);
    return (l.hintLeftIn(money(left), b.category.name), teal.$1, teal.$2);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cats = _isExpense ? s.expenseCategories : s.incomeCategories;
    final accent = _isExpense ? AppColors.navy : AppColors.positive;
    final (hint, hintBg, hintFg) = _hint(s);
    final l = context.l10n;
    final decimals = AppFormat.currency.decimals > 0;
    final editing = widget.editing != null;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Fixed part: the typed amount stays in sight while scrolling to the keypad.
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BackHeader(title: editing ? l.editTx : l.newTransaction, closeIcon: true, backBg: AppColors.fill),
                  const SizedBox(height: 14),
                  Segmented<TxType>(items: [(TxType.expense, l.expense), (TxType.income, l.income)], value: _type, selectedColor: accent, onChanged: _setType),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 78,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Semantics(
                            liveRegion: true,
                            child: Amount('${_isExpense ? minus : '+'}$_display', size: 40, unitSize: 20, color: _isExpense ? AppColors.ink : AppColors.positive, letterSpacing: -1.2),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: hintBg, borderRadius: BorderRadius.circular(999)),
                          child: Text(
                            hint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ts(12, weight: FontWeight.w600, color: hintFg, tabular: true),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.border),
            Expanded(
              child: SingleChildScrollView(
                key: const Key('ajout-scroll'),
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GridView.count(
                      crossAxisCount: _isExpense ? 4 : 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: _isExpense ? 80 / 62 : 109 / 62,
                      children: [
                        for (final c in cats) _CategoryButton(category: c, selected: c.id == _cat, accent: accent, onTap: () => _chooseCategory(c.id)),
                        _NewCategoryButton(
                          onTap: () async {
                            final c = await showNewCategorySheet(context, type: _type, lockType: true);
                            if (c != null && mounted) _chooseCategory(c.id);
                          },
                        ),
                      ],
                    ),
                    _SubcategoryChoice(
                      subs: s.subcategoriesOf(_cat),
                      selected: s.subcategory(_subId),
                      accent: accent,
                      onSelect: (id) => setState(() => _subId = id),
                      onCreate: () => _createSub(s),
                    ),
                    if (_offersGoal(s)) ...[
                      const SizedBox(height: 14),
                      _GoalChoice(goals: s.goals, selected: _goal(s)?.id, accent: accent, onSelect: (id) => setState(() => _goalId = id), onCreate: () => _createGoal(s)),
                    ],
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        PillChip(label: l.today, selected: _date == _DateChoice.today, radius: 12, activeColor: accent, onTap: () => _chooseDate(_DateChoice.today)),
                        const SizedBox(width: 8),
                        PillChip(label: l.yesterday, selected: _date == _DateChoice.yesterday, radius: 12, activeColor: accent, onTap: () => _chooseDate(_DateChoice.yesterday)),
                        const SizedBox(width: 8),
                        if (_date == _DateChoice.other && _otherDate != null)
                          PillChip(label: dayMonth(_otherDate!), selected: true, radius: 12, activeColor: accent, onTap: () => _pickDate(s))
                        else
                          Semantics(
                            button: true,
                            label: l.pickOtherDate,
                            child: Material(
                              color: AppColors.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(color: AppColors.border),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _pickDate(s),
                                child: const SizedBox(width: 44, height: 40, child: Center(child: AppIcon(AppIcons.calendar, size: 18))),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(color: AppColors.fill, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          const AppIcon(AppIcons.pencil, size: 18, color: AppColors.muted),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _note,
                              style: ts(14),
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                hintText: l.noteHint,
                                hintStyle: ts(14, color: const Color(0xFF7A8799)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      childAspectRatio: 112 / 48,
                      children: [
                        for (final k in ['1', '2', '3', '4', '5', '6', '7', '8', '9', decimals ? 'dec' : '000', '0', 'back'])
                          Semantics(
                            button: true,
                            label: switch (k) {
                              'back' => l.keyErase,
                              '000' => l.keyThreeZeros,
                              'dec' => l.keyDecimal,
                              _ => k,
                            },
                            excludeSemantics: true,
                            child: Material(
                              color: AppColors.fill,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => _press(k),
                                onLongPress: k == 'back' ? () => setState(() => _amount = '') : null,
                                child: Center(
                                  child: k == 'back'
                                      ? const AppIcon(AppIcons.backspace, size: 24, color: AppColors.ink)
                                      : Text(k == 'dec' ? decimalSeparator : k, style: ts(22, weight: FontWeight.w600, tabular: true)),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(label: editing ? l.saveChanges : (_isExpense ? l.saveExpense : l.saveIncome), icon: AppIcons.check, onTap: _value > 0 ? () => _save(s) : null),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const AppIcon(AppIcons.cloudCheck, size: 14, color: AppColors.muted),
                        const SizedBox(width: 6),
                        Text(l.savedOffline, style: ts(11, color: AppColors.muted)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Optional subcategory of the chosen category: « Aucune », one of them, or
/// a new one. Without any subcategory yet, only a discreet link is shown.
class _SubcategoryChoice extends StatelessWidget {
  const _SubcategoryChoice({required this.subs, required this.selected, required this.accent, required this.onSelect, required this.onCreate});
  final List<Subcategory> subs;

  /// May be archived (correcting an older operation): it is then still shown.
  final Subcategory? selected;
  final Color accent;
  final ValueChanged<String?> onSelect;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final shown = [...subs, if (selected != null && !subs.any((x) => x.id == selected!.id)) selected!];
    if (shown.isEmpty) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: onCreate,
          style: TextButton.styleFrom(foregroundColor: AppColors.teal, padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8)),
          icon: const AppIcon(AppIcons.plus, size: 16, color: AppColors.teal, strokeWidth: 2.2),
          label: Text(l.subAddLink, style: ts(13, weight: FontWeight.w600, color: AppColors.teal)),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: l.subLabel, style: ts(13, weight: FontWeight.w700)),
                TextSpan(text: ' · ${l.optional}', style: ts(13, color: AppColors.muted)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            child: Row(
              children: [
                for (final chip in [
                  PillChip(label: l.subNone, selected: selected == null, radius: 12, activeColor: accent, onTap: () => onSelect(null)),
                  for (final x in shown) PillChip(label: x.name, selected: x.id == selected?.id, radius: 12, activeColor: accent, onTap: () => onSelect(x.id)),
                  PillChip(
                    label: l.subNewShort,
                    selected: false,
                    radius: 12,
                    leading: const AppIcon(AppIcons.plus, size: 16, color: AppColors.teal, strokeWidth: 2.2),
                    onTap: onCreate,
                  ),
                ]) ...[chip, const SizedBox(width: 8)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Optional choice of the savings goal: « Aucun » (free saving), one of the
/// goals, or a new one.
class _GoalChoice extends StatelessWidget {
  const _GoalChoice({required this.goals, required this.selected, required this.accent, required this.onSelect, required this.onCreate});
  final List<SavingsGoal> goals;
  final String? selected;
  final Color accent;
  final ValueChanged<String?> onSelect;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: l.txGoalLabel, style: ts(13, weight: FontWeight.w700)),
              TextSpan(text: ' · ${l.optional}', style: ts(13, color: AppColors.muted)),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(goals.isEmpty ? l.txGoalNoneYet : l.txGoalHelp, style: ts(12, color: AppColors.muted, height: 1.35)),
        const SizedBox(height: 10),
        // One line, scrolled sideways when there are many goals.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (final chip in [
                PillChip(label: l.txGoalNone, selected: selected == null, radius: 12, activeColor: accent, onTap: () => onSelect(null)),
                for (final g in goals) PillChip(label: g.name, selected: g.id == selected, radius: 12, activeColor: accent, onTap: () => onSelect(g.id)),
                PillChip(
                  label: l.newGoal,
                  selected: false,
                  radius: 12,
                  leading: const AppIcon(AppIcons.plus, size: 16, color: AppColors.teal, strokeWidth: 2.2),
                  onTap: onCreate,
                ),
              ]) ...[chip, const SizedBox(width: 8)],
            ],
          ),
        ),
      ],
    );
  }
}

class _NewCategoryButton extends StatelessWidget {
  const _NewCategoryButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: context.l10n.createCategory,
      excludeSemantics: true,
      child: Material(
        color: AppColors.fill,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(AppIcons.plus, size: 20, color: AppColors.teal, strokeWidth: 2.2),
              const SizedBox(height: 4),
              Text(
                context.l10n.newShort,
                style: ts(11, weight: FontWeight.w700, color: AppColors.teal),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({required this.category, required this.selected, required this.accent, required this.onTap});
  final Category category;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.slate;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? accent : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? accent : AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIcon(category.icon, size: 20, color: fg),
                const SizedBox(height: 4),
                Text(
                  category.shortLabel,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ts(11, weight: FontWeight.w600, color: fg, height: 1.15),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
