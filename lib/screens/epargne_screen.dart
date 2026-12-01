import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/common.dart';

/// 4 · Épargne — objectifs, reliés à la catégorie « Épargne » du budget.
class EpargneScreen extends StatelessWidget {
  const EpargneScreen({super.key});

  static const _tipAmount = 25000;
  static const _quickAmount = 10000;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cap = s.caps['epargne'] ?? 0;
    final showTip = !s.savingTipDismissed && s.budgetLeft >= _tipAmount * 2;
    final safety = s.goals.first;

    return PageScroll(children: [
      PageTitle('Épargne',
          action: SquareIconButton(
            icon: AppIcons.plus,
            label: 'Créer un objectif',
            bg: AppColors.navy,
            fg: Colors.white,
            iconSize: 22,
            strokeWidth: 2.2,
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Création d’objectif : bientôt disponible'))),
          )),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(color: AppColors.teal, borderRadius: BorderRadius.circular(28)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Total épargné', style: ts(13, weight: FontWeight.w500, color: const Color(0xFFD3ECEF))),
          const SizedBox(height: 6),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Amount(s.mask(fmt(s.totalSaved)), size: 38, unitSize: 18, color: Colors.white, letterSpacing: -1)),
          const SizedBox(height: 6),
          Row(children: [
            const AppIcon(AppIcons.trendUp, size: 16, color: Colors.white, strokeWidth: 2),
            const SizedBox(width: 6),
            Expanded(child: Text('${s.mask(fmtSigned(s.savedThisMonth))} FCFA mis de côté en ${monthNames[s.month - 1]}', style: ts(13, weight: FontWeight.w600, color: Colors.white, tabular: true))),
          ]),
          const SizedBox(height: 16),
          ProgressTrack(value: cap == 0 ? 0 : s.savedThisMonth / cap, color: Colors.white, trackColor: Colors.white.withValues(alpha: 0.18)),
          const SizedBox(height: 6),
          Text('Catégorie Épargne du budget : ${s.mask(fmt(s.savedThisMonth))} / ${fmt(cap)} FCFA prévus', style: ts(12, color: const Color(0xFFD3ECEF), tabular: true)),
        ]),
      ),
      if (showTip)
        AppCard(
          border: Border.all(color: const Color(0xFF9FC9D1)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const IconTile(icon: AppIcons.bulb, bg: AppColors.tealSoft, fg: AppColors.teal, size: 36, radius: 12, iconSize: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(TextSpan(style: ts(14, color: AppColors.slate, height: 1.45), children: [
                  TextSpan(text: 'Vous avez ${fcfa(s.budgetLeft)} de marge ce mois-ci. ', style: ts(14, weight: FontWeight.w700, height: 1.45)),
                  TextSpan(text: 'Mettre ${fcfa(_tipAmount)} de côté pour votre ${safety.name.toLowerCase()} ?'),
                ])),
              ),
            ]),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              TextButton(
                onPressed: s.dismissSavingTip,
                style: TextButton.styleFrom(foregroundColor: AppColors.slate, minimumSize: const Size(0, 40)),
                child: Text('Plus tard', style: ts(13, weight: FontWeight.w600, color: AppColors.slate)),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () {
                  s.contribute(safety, _tipAmount);
                  s.dismissSavingTip();
                },
                style: FilledButton.styleFrom(backgroundColor: AppColors.teal, minimumSize: const Size(0, 40), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                child: Text('Épargner ${fcfa(_tipAmount)}', style: ts(13, weight: FontWeight.w700, color: Colors.white)),
              ),
            ]),
          ]),
        ),
      Padding(padding: const EdgeInsets.only(top: 4), child: Text('Mes objectifs', style: ts(17, weight: FontWeight.w700))),
      for (final g in s.goals) _GoalCard(goal: g, state: s, onAdd: () => s.contribute(g, _quickAmount)),
    ]);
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

  String get _forecast {
    final left = goal.target - goal.saved;
    if (left <= 0) return 'Objectif atteint, bravo !';
    if (goal.deadlineMonths != null) {
      final perMonth = (left / goal.deadlineMonths! / 500).ceil() * 500;
      return 'Mettre ${fmt(perMonth)} FCFA/mois pour être prêt en ${_when(goal.deadlineMonths!)}';
    }
    final m = goal.monthly ?? 1;
    return 'À ${fmt(m)} FCFA/mois : atteint en ${_when((left / m).ceil())}';
  }

  @override
  Widget build(BuildContext context) {
    final ratio = (goal.saved / goal.target).clamp(0.0, 1.0);
    return AppCard(
      radius: 22,
      child: Column(children: [
        Row(children: [
          IconTile(icon: goal.icon, bg: goal.bg, fg: goal.fg, size: 48, radius: 16, iconSize: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(goal.name, style: ts(15, weight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text('${state.mask(fmt(goal.saved))} sur ${fmt(goal.target)} FCFA', style: ts(13, color: AppColors.muted, tabular: true)),
            ]),
          ),
          Text(pct(ratio), style: ts(20, weight: FontWeight.w800, color: goal.fg, tabular: true)),
        ]),
        const SizedBox(height: 12),
        ProgressTrack(value: ratio, color: goal.fill, height: 10),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: Text(_forecast, style: ts(12, color: AppColors.slate, height: 1.4, tabular: true))),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: 'Ajouter ${fcfa(EpargneScreen._quickAmount)} à ${goal.name}',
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
              child: Text('+ ${fmt(EpargneScreen._quickAmount)}', style: ts(13, weight: FontWeight.w700, color: AppColors.navy, tabular: true)),
            ),
          ),
        ]),
      ]),
    );
  }
}
