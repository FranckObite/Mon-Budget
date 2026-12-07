import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/category_sheet.dart';
import '../widgets/common.dart';

/// 9 · Définir le budget — budget global et plafonds par catégorie (spec 3.1).
class BudgetEditScreen extends StatefulWidget {
  const BudgetEditScreen({super.key});

  @override
  State<BudgetEditScreen> createState() => _BudgetEditScreenState();
}

class _BudgetEditScreenState extends State<BudgetEditScreen> {
  late int _global;
  late Map<String, int> _caps;
  late bool _repeat;
  bool _init = false;

  /// 5 000 FCFA / 5 € per category, 10 000 FCFA / 10 € for the total.
  int get _step => Money.pivot(5);
  int get _globalStep => Money.pivot(10);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    final s = AppScope.read(context);
    _global = s.globalBudget;
    _caps = Map.of(s.caps);
    _repeat = s.repeatBudget;
    _init = true;
  }

  /// Lets the user type an amount instead of stepping to it.
  Future<int?> _typeAmount(String title, int current) =>
      showDialog<int>(context: context, builder: (_) => _AmountDialog(title: title, initial: current));

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    final alloc = _caps.values.fold(0, (a, b) => a + b);
    final left = _global - alloc;
    final (leftLabel, leftColor) = left == 0
        ? (l.allAllocated, AppColors.heroBar)
        : left > 0
        ? (l.leftToAllocate(money(left)), const Color(0xFFFFD08A))
        : (l.overAllocated(money(left)), const Color(0xFFFFB4A6));
    final cats = s.expenseCategories;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            BackHeader(title: capitalize(l.budgetMonthTitle(ofMonth(s.month)))),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(26)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l.globalBudgetOfMonth,
                    style: ts(13, weight: FontWeight.w500, color: AppColors.heroMuted),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _StepButton(
                        icon: AppIcons.minusLine,
                        label: l.decreaseGlobal(money(_globalStep)),
                        dark: true,
                        onTap: () => setState(() => _global = (_global - _globalStep).clamp(0, 1 << 31)),
                      ),
                      Expanded(
                        child: Semantics(
                          button: true,
                          label: l.typeGlobal,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () async {
                              final v = await _typeAmount(l.globalBudgetOfMonth, _global);
                              if (v != null) setState(() => _global = v);
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Center(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Amount(fmt(_global), size: 34, unitSize: 16, color: Colors.white, letterSpacing: -1),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      _StepButton(icon: AppIcons.plus, label: l.increaseGlobal(money(_globalStep)), dark: true, onTap: () => setState(() => _global += _globalStep)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    l.monthIncomeUnbudgeted(money(s.income), moneySigned(s.income - _global)),
                    textAlign: TextAlign.center,
                    style: ts(12, color: AppColors.heroMuted, tabular: true),
                  ),
                  const SizedBox(height: 14),
                  ProgressTrack(value: _global == 0 ? 0 : alloc / _global, color: leftColor, height: 10, trackColor: Colors.white.withValues(alpha: 0.14)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            style: ts(12, color: AppColors.heroMuted, tabular: true),
                            children: [
                              TextSpan(text: l.allocatedLabel),
                              TextSpan(
                                text: money(alloc),
                                style: ts(12, weight: FontWeight.w700, color: Colors.white, tabular: true),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Text(
                        leftLabel,
                        style: ts(12, weight: FontWeight.w700, color: leftColor, tabular: true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(l.capsTitle, style: ts(16, weight: FontWeight.w700)),
                  ),
                  Text(
                    l.tapToType,
                    style: ts(12, weight: FontWeight.w600, color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            AppCard(
              radius: 22,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: [
                  for (var i = 0; i < cats.length; i++)
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        border: i == cats.length - 1 ? null : const Border(bottom: BorderSide(color: AppColors.hairline)),
                      ),
                      child: Row(
                        children: [
                          IconTile.category(cats[i], size: 36, radius: 11, iconSize: 18),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(cats[i].name, style: ts(14, weight: FontWeight.w600, height: 1.25)),
                                Text(l.spentAmount(fmt(s.spentIn(cats[i].id))), style: ts(11, color: AppColors.muted, tabular: true)),
                              ],
                            ),
                          ),
                          _StepButton(
                            icon: AppIcons.minusLine,
                            label: l.decreaseCategory(cats[i].name),
                            onTap: () => setState(() => _caps[cats[i].id] = ((_caps[cats[i].id] ?? 0) - _step).clamp(0, 1 << 31)),
                          ),
                          Semantics(
                            button: true,
                            label: l.typeCap(cats[i].name),
                            excludeSemantics: true,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () async {
                                final v = await _typeAmount(cats[i].name, _caps[cats[i].id] ?? 0);
                                if (v != null) setState(() => _caps[cats[i].id] = v);
                              },
                              child: SizedBox(
                                width: 74,
                                height: 36,
                                child: Center(
                                  child: Text(
                                    fmt(_caps[cats[i].id] ?? 0),
                                    textAlign: TextAlign.center,
                                    style: ts(14, weight: FontWeight.w700, tabular: true),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          _StepButton(icon: AppIcons.plus, label: l.increaseCategory(cats[i].name), onTap: () => setState(() => _caps[cats[i].id] = (_caps[cats[i].id] ?? 0) + _step)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () async {
                  final c = await showNewCategorySheet(context, lockType: true);
                  if (c != null && mounted) setState(() => _caps[c.id] = 0);
                },
                icon: const AppIcon(AppIcons.plus, size: 18, color: AppColors.teal, strokeWidth: 2.2),
                label: Text(l.addCategory, style: ts(14, weight: FontWeight.w700, color: AppColors.teal)),
              ),
            ),
            const SizedBox(height: 4),
            AppCard(
              radius: 22,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.repeatMonthly, style: ts(14, weight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(l.repeatMonthlySub, style: ts(12, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AppSwitch(value: _repeat, label: l.repeatMonthly, onChanged: (v) => setState(() => _repeat = v)),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.fromLTRB(20, 14, 20, 14 + MediaQuery.paddingOf(context).bottom),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.divider)),
        ),
        child: PrimaryButton(
          label: l.saveBudget,
          icon: AppIcons.check,
          onTap: () {
            s.saveBudget(global: _global, caps: _caps, repeat: _repeat);
            final messenger = ScaffoldMessenger.of(context);
            Navigator.of(context).pop();
            messenger.showSnackBar(SnackBar(content: Text(l.budgetSavedSnack(money(_global)))));
          },
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.label, required this.onTap, this.dark = false});
  final String icon;
  final String label;
  final VoidCallback onTap;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final size = dark ? 40.0 : 36.0;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: dark ? Colors.white.withValues(alpha: 0.12) : AppColors.background,
        borderRadius: BorderRadius.circular(dark ? 12 : 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(dark ? 12 : 10),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: AppIcon(icon, size: dark ? 18 : 16, color: dark ? Colors.white : AppColors.navy, strokeWidth: 2.2),
            ),
          ),
        ),
      ),
    );
  }
}

/// Amount entry dialog. It owns its [TextEditingController] so the controller
/// is disposed only once the dialog has fully closed (after its exit
/// animation), never while the field is still on screen.
class _AmountDialog extends StatefulWidget {
  const _AmountDialog({required this.title, required this.initial});

  final String title;
  final int initial;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final _c = TextEditingController(text: widget.initial == 0 ? '' : '${Money.toMajor(widget.initial)}'.replaceAll('.', decimalSeparator));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(parseAmount(_c.text) ?? 0);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(widget.title, style: ts(17, weight: FontWeight.w700)),
      content: TextField(
        controller: _c,
        autofocus: true,
        keyboardType: TextInputType.numberWithOptions(decimal: AppFormat.currency.decimals > 0),
        style: ts(18, weight: FontWeight.w700, tabular: true),
        onSubmitted: (_) => _done(),
        decoration: fieldDecoration('0', suffixText: AppFormat.currency.symbol),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.cancel, style: ts(14, weight: FontWeight.w600, color: AppColors.slate)),
        ),
        TextButton(
          onPressed: _done,
          child: Text(context.l10n.validate, style: ts(14, weight: FontWeight.w700, color: AppColors.teal)),
        ),
      ],
    );
  }
}
