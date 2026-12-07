import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';

/// 4 · Épargne — objectifs, reliés à la catégorie « Épargne » du budget.
class EpargneScreen extends StatelessWidget {
  const EpargneScreen({super.key});

  /// 25 000 FCFA / 25 € suggested, 10 000 FCFA / 10 € per quick deposit.
  static int get _tipAmount => Money.pivot(25);
  static int get _quickAmount => Money.pivot(10);

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    final cap = s.caps['epargne'] ?? 0;
    final safety = s.goals.where((g) => g.saved < g.target).firstOrNull;
    final showTip = safety != null && !s.savingTipDismissed && s.hasBudget && s.budgetLeft >= _tipAmount * 2;

    return PageScroll(
      children: [
        PageTitle(
          l.navSavings,
          action: SquareIconButton(icon: AppIcons.plus, label: l.createGoal, bg: AppColors.navy, fg: Colors.white, iconSize: 22, strokeWidth: 2.2, onTap: () => showNewGoalSheet(context)),
        ),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(28)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.totalSaved,
                style: ts(13, weight: FontWeight.w500, color: const Color(0xFFD3ECEF)),
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Amount(s.mask(fmt(s.totalSaved)), size: 38, unitSize: 18, color: Colors.white, letterSpacing: -1),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const AppIcon(AppIcons.trendUp, size: 16, color: Colors.white, strokeWidth: 2),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      l.savedInMonth(s.maskMoney(s.savedThisMonth, signed: true), monthNames[s.month - 1]),
                      style: ts(13, weight: FontWeight.w600, color: Colors.white, tabular: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ProgressTrack(value: cap == 0 ? 0 : s.savedThisMonth / cap, color: Colors.white, trackColor: Colors.white.withValues(alpha: 0.18)),
              const SizedBox(height: 6),
              Text(
                cap == 0 ? l.noSavingsCap : l.savingsCapProgress(s.mask(fmt(s.savedThisMonth)), money(cap)),
                style: ts(12, color: const Color(0xFFD3ECEF), tabular: true),
              ),
            ],
          ),
        ),
        if (showTip)
          AppCard(
            border: Border.all(color: const Color(0xFF9FC9D1)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const IconTile(icon: AppIcons.bulb, bg: AppColors.tealSoft, fg: AppColors.teal, size: 36, radius: 12, iconSize: 18),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: ts(14, color: AppColors.slate, height: 1.45),
                          children: [
                            TextSpan(
                              text: l.tipMargin(money(s.budgetLeft)),
                              style: ts(14, weight: FontWeight.w700, height: 1.45),
                            ),
                            TextSpan(text: l.tipPutAside(money(_tipAmount), safety.name)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: s.dismissSavingTip,
                      style: TextButton.styleFrom(foregroundColor: AppColors.slate, minimumSize: const Size(0, 40)),
                      child: Text(
                        l.later,
                        style: ts(13, weight: FontWeight.w600, color: AppColors.slate),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        s.contribute(safety, _tipAmount);
                        s.dismissSavingTip();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.teal,
                        minimumSize: const Size(0, 40),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        l.saveAmount(money(_tipAmount)),
                        style: ts(13, weight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(l.myGoals, style: ts(17, weight: FontWeight.w700)),
        ),
        if (s.goals.isEmpty)
          AppCard(
            radius: 22,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                const IconTile(icon: AppIcons.shield, bg: AppColors.tealSoft, fg: AppColors.teal, size: 52, radius: 16, iconSize: 24),
                const SizedBox(height: 12),
                Text(l.noGoals, style: ts(15, weight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(
                  l.noGoalsBody,
                  textAlign: TextAlign.center,
                  style: ts(13, color: AppColors.muted, height: 1.45),
                ),
                const SizedBox(height: 14),
                PrimaryButton(label: l.createGoal, icon: AppIcons.plus, color: AppColors.teal, onTap: () => showNewGoalSheet(context)),
              ],
            ),
          ),
        for (final g in s.goals) _GoalCard(goal: g, state: s, onAdd: () => s.contribute(g, _quickAmount)),
      ],
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.goal, required this.state, required this.onAdd});
  final SavingsGoal goal;
  final AppState state;
  final VoidCallback onAdd;

  String _when(int months) {
    final d = DateTime(state.year, state.month + months);
    return '${monthAbbr[d.month - 1]} ${d.year}';
  }

  String _forecast(AppLocalizations l) {
    final left = goal.target - goal.saved;
    if (left <= 0) return l.goalReached;
    final months = goal.monthsLeft(state.now);
    if (months != null) {
      final perMonth = Money.ceil(left / months, Money.pivot(0.5));
      return l.goalPerMonthBy(money(perMonth), _when(months));
    }
    final m = goal.monthly;
    if (m == null || m <= 0) return l.goalStillToSave(money(left));
    return l.goalAtMonthly(money(m), _when((left / m).ceil()));
  }

  @override
  Widget build(BuildContext context) {
    final ratio = goal.target <= 0 ? 1.0 : (goal.saved / goal.target).clamp(0.0, 1.0);
    final l = context.l10n;
    return AppCard(
      radius: 22,
      child: Column(
        children: [
          Row(
            children: [
              IconTile(icon: goal.icon, bg: goal.bg, fg: goal.fg, size: 48, radius: 16, iconSize: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(goal.name, style: ts(15, weight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(l.goalSavedOf(state.mask(fmt(goal.saved)), money(goal.target)), style: ts(13, color: AppColors.muted, tabular: true)),
                  ],
                ),
              ),
              Text(
                pct(ratio),
                style: ts(20, weight: FontWeight.w800, color: goal.fg, tabular: true),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ProgressTrack(value: ratio, color: goal.fill, height: 10),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(_forecast(l), style: ts(12, color: AppColors.slate, height: 1.4, tabular: true)),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: l.addToGoal(money(EpargneScreen._quickAmount), goal.name),
                excludeSemantics: true,
                child: OutlinedButton(
                  onPressed: onAdd,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    minimumSize: const Size(0, 36),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    side: const BorderSide(color: AppColors.border),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    '+ ${fmt(EpargneScreen._quickAmount)}',
                    style: ts(13, weight: FontWeight.w700, color: AppColors.navy, tabular: true),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _GoalPlan { monthly, dated }

/// Opens the "Nouvel objectif" form.
Future<void> showNewGoalSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: AppColors.surface,
  showDragHandle: true,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  builder: (_) => const _NewGoalSheet(),
);

class _NewGoalSheet extends StatefulWidget {
  const _NewGoalSheet();

  @override
  State<_NewGoalSheet> createState() => _NewGoalSheetState();
}

class _NewGoalSheetState extends State<_NewGoalSheet> {
  final _name = TextEditingController();
  final _target = TextEditingController();
  final _monthly = TextEditingController();
  String _style = 'secu';
  _GoalPlan _plan = _GoalPlan.monthly;
  int _months = 12;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _monthly.dispose();
    super.dispose();
  }

  void _save() {
    final target = parseAmount(_target.text);
    final monthly = parseAmount(_monthly.text);
    final l = context.l10n;
    if (_name.text.trim().isEmpty) return setState(() => _error = l.goalNameMissing);
    if (target == null || target <= 0) return setState(() => _error = l.goalTargetMissing);
    final s = AppScope.read(context);
    s.addGoal(name: _name.text, target: target, style: _style, monthly: _plan == _GoalPlan.monthly ? monthly : null, deadline: _plan == _GoalPlan.dated ? DateTime(s.year, s.month + _months) : null);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text(l.goalCreatedSnack(_name.text.trim()))));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final due = DateTime(s.year, s.month + _months);
    final l = context.l10n;
    final amountKeyboard = TextInputType.numberWithOptions(decimal: AppFormat.currency.decimals > 0);
    String styleName(String key) => switch (key) {
      'ecole' => l.goalStyleEcole,
      'pc' => l.goalStylePc,
      'maison' => l.goalStyleMaison,
      'auto' => l.goalStyleAuto,
      'sante' => l.goalStyleSante,
      _ => l.goalStyleSecu,
    };
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l.newGoal, style: ts(20, weight: FontWeight.w800)),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final e in Catalog.goalStyles.entries) ...[
                  if (e.key != Catalog.goalStyles.keys.first) const SizedBox(width: 8),
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: e.key == _style,
                      label: l.goalStyleLabel(styleName(e.key)),
                      child: GestureDetector(
                        onTap: () => setState(() => _style = e.key),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: e.value.bg,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: e.key == _style ? e.value.fg : Colors.transparent, width: 2),
                          ),
                          child: AppIcon(e.value.icon, size: 20, color: e.value.fg),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            FieldLabel(l.goalName),
            TextField(controller: _name, style: ts(15), textCapitalization: TextCapitalization.sentences, textInputAction: TextInputAction.next, decoration: fieldDecoration(l.goalNameHint)),
            const SizedBox(height: 14),
            FieldLabel(l.goalTarget),
            TextField(
              controller: _target,
              style: ts(15, tabular: true),
              keyboardType: amountKeyboard,
              decoration: fieldDecoration(l.exampleAmount(fmt(Money.pivot(500))), suffixText: AppFormat.currency.symbol),
            ),
            const SizedBox(height: 16),
            Segmented<_GoalPlan>(items: [(_GoalPlan.monthly, l.planMonthly), (_GoalPlan.dated, l.planDated)], value: _plan, onChanged: (v) => setState(() => _plan = v)),
            const SizedBox(height: 14),
            if (_plan == _GoalPlan.monthly) ...[
              FieldLabel(l.monthlyOptional),
              TextField(
                controller: _monthly,
                style: ts(15, tabular: true),
                keyboardType: amountKeyboard,
                decoration: fieldDecoration(l.exampleAmount(fmt(Money.pivot(30))), suffixText: AppFormat.currency.symbol),
              ),
            ] else
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)),
                child: Row(
                  children: [
                    IconButton(tooltip: l.monthEarlier, onPressed: _months > 1 ? () => setState(() => _months--) : null, icon: const AppIcon(AppIcons.minusLine, size: 18, strokeWidth: 2.2)),
                    Expanded(
                      child: Column(
                        children: [
                          Text('${capitalize(monthNames[due.month - 1])} ${due.year}', style: ts(16, weight: FontWeight.w700)),
                          Text(l.inMonths(_months), style: ts(12, color: AppColors.muted)),
                        ],
                      ),
                    ),
                    IconButton(tooltip: l.monthLater, onPressed: _months < 120 ? () => setState(() => _months++) : null, icon: const AppIcon(AppIcons.plus, size: 18, strokeWidth: 2.2)),
                  ],
                ),
              ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: ts(12, weight: FontWeight.w600, color: AppColors.negative),
              ),
            ],
            const SizedBox(height: 18),
            PrimaryButton(label: l.createTheGoal, icon: AppIcons.check, onTap: _save),
          ],
        ),
      ),
    );
  }
}
