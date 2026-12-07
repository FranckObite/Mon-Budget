import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import '../widgets/category_sheet.dart';
import '../widgets/common.dart';

/// 2 · Nouvelle opération — saisie rapide, fonctionne hors connexion.
class AjoutScreen extends StatefulWidget {
  const AjoutScreen({super.key, this.initialType = TxType.expense});

  /// Tab shown on opening: the home cards open it on Revenu or Dépense.
  final TxType initialType;

  @override
  State<AjoutScreen> createState() => _AjoutScreenState();
}

enum _DateChoice { today, yesterday, other }

class _AjoutScreenState extends State<AjoutScreen> {
  late TxType _type = widget.initialType;
  String _amount = '';
  late String _cat = _type == TxType.expense ? 'alim' : 'salaire';
  _DateChoice _date = _DateChoice.today;
  DateTime? _otherDate;
  final _note = TextEditingController();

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
      });
    }
  }

  void _save(AppState s) {
    final today = dayOnly(s.now);
    final (date, hasTime) = switch (_date) {
      _DateChoice.today => (s.now, true),
      _DateChoice.yesterday => (today.subtract(const Duration(days: 1)).add(const Duration(hours: 12)), false),
      _DateChoice.other => (_otherDate!.add(const Duration(hours: 12)), false),
    };
    s.addTransaction(type: _type, categoryId: _cat, amount: _value, date: date, hasTime: hasTime, note: _note.text);
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(_isExpense ? l.savedExpenseSnack(money(_value)) : l.savedIncomeSnack(money(_value)))));
  }

  (String, Color, Color) _hint(AppState s) {
    final l = context.l10n;
    const teal = (Color(0xFFE3F1EE), Color(0xFF145A68));
    const amber = (Color(0xFFFFF1DC), Color(0xFF7A3E05));
    const red = (Color(0xFFFDE8E4), Color(0xFF9B1C14));
    if (!_isExpense) return (l.hintIncome, AppColors.positiveBg, const Color(0xFF0B5E49));
    final b = s.budgets.firstWhere((b) => b.category.id == _cat);
    final after = b.spent + _value;
    final left = b.cap - after;
    if (b.cap > 0 && b.spent >= b.cap) {
      final txt = b.spent > b.cap ? l.hintAlreadyOver(money(b.spent - b.cap)) : l.hintReached;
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
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight - 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BackHeader(title: l.newTransaction, closeIcon: true, backBg: AppColors.background),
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
                    const SizedBox(height: 14),
                    GridView.count(
                      crossAxisCount: _isExpense ? 4 : 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: _isExpense ? 80 / 62 : 109 / 62,
                      children: [
                        for (final c in cats) _CategoryButton(category: c, selected: c.id == _cat, accent: accent, onTap: () => setState(() => _cat = c.id)),
                        _NewCategoryButton(
                          onTap: () async {
                            final c = await showNewCategorySheet(context, type: _type, lockType: true);
                            if (c != null && mounted) setState(() => _cat = c.id);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        PillChip(label: l.today, selected: _date == _DateChoice.today, radius: 12, activeColor: accent, onTap: () => setState(() => _date = _DateChoice.today)),
                        const SizedBox(width: 8),
                        PillChip(label: l.yesterday, selected: _date == _DateChoice.yesterday, radius: 12, activeColor: accent, onTap: () => setState(() => _date = _DateChoice.yesterday)),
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
                      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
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
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => _press(k),
                                onLongPress: k == 'back' ? () => setState(() => _amount = '') : null,
                                child: Center(
                                  child: k == 'back' ? const AppIcon(AppIcons.backspace, size: 24, color: AppColors.ink) : Text(k == 'dec' ? decimalSeparator : k, style: ts(22, weight: FontWeight.w600, tabular: true)),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(label: _isExpense ? l.saveExpense : l.saveIncome, icon: AppIcons.check, onTap: _value > 0 ? () => _save(s) : null),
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
            );
          },
        ),
      ),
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
        color: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(AppIcons.plus, size: 20, color: AppColors.teal, strokeWidth: 2.2),
              const SizedBox(height: 4),
              Text(context.l10n.newShort, style: ts(11, weight: FontWeight.w700, color: AppColors.teal)),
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
