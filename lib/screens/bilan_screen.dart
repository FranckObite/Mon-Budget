import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../widgets/common.dart';

const _splitColors = [AppColors.navy, AppColors.ok, AppColors.warn70, Color(0xFF5D7CA6), AppColors.chartIdle];

/// 10 · Bilan de fin de mois — répond aux 6 questions du cahier des charges (§5).
class BilanScreen extends StatelessWidget {
  const BilanScreen({super.key, this.month});

  /// Month to report; defaults to the last closed month.
  final ArchivedMonth? month;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final a = month ?? s.lastClosedMonth;
    if (a == null) return const _NoReport();
    final name = monthNames[a.month - 1];
    final positive = a.balance >= 0;
    final overs = a.overCategories;

    final split = a.spentByCategory.entries.toList()..sort((x, y) => y.value.compareTo(x.value));
    final top = split.take(4).toList();
    final rest = split.skip(4).fold(0, (acc, e) => acc + e.value);
    final parts = <(String, double)>[for (final e in top) (_label(s, e.key), e.value / a.spent), if (rest > 0) ('Autres', rest / a.spent)];
    final incomeLine = a.incomeByCategory.entries.map((e) => '${s.category(e.key).name.split(' ').first} ${fmt(e.value)}').join(' · ');
    final tips = [
      for (final id in overs) ?Catalog.tips[id],
      if (a.saved < (a.caps['epargne'] ?? 0)) 'Programmez ${fcfa(a.caps['epargne'] ?? 0)} d’épargne le 1er de chaque mois.',
      if (overs.isEmpty) 'Tous vos budgets sont respectés : pensez à augmenter votre épargne.',
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            BackHeader(
              title: 'Bilan ${s.ofMonth(a.month)}',
              trailing: SquareIconButton(icon: AppIcons.download, label: 'Exporter le bilan', onTap: () => Navigator.of(context).pushNamed(Routes.export)),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(28)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${capitalize(name)} ${a.year} · mois clôturé',
                          style: ts(13, weight: FontWeight.w500, color: AppColors.heroMuted),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: positive ? AppColors.heroBar : const Color(0xFFFFB4A6), borderRadius: BorderRadius.circular(999)),
                        child: Text(
                          positive ? 'Positif' : 'Négatif',
                          style: ts(12, weight: FontWeight.w700, color: const Color(0xFF0F3A33)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(positive ? 'Il vous est resté' : 'Vous avez dépensé de plus', style: ts(14, color: AppColors.heroMuted)),
                  const SizedBox(height: 6),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Amount(s.mask(fmtSigned(a.balance)), size: 40, unitSize: 20, color: Colors.white, letterSpacing: -1),
                  ),
                  const SizedBox(height: 6),
                  Text('soit ${pct(a.income == 0 ? 0 : a.balance / a.income)} de vos revenus du mois', style: ts(13, color: AppColors.heroMuted)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _Question(
              icon: AppIcons.arrowUpRight,
              bg: AppColors.positiveBg,
              fg: AppColors.positive,
              question: 'Combien ai-je gagné ?',
              detail: incomeLine,
              value: s.mask(fmt(a.income)),
              valueColor: AppColors.positive,
            ),
            const SizedBox(height: 12),
            _Question(
              icon: AppIcons.arrowDownLeft,
              bg: AppColors.negativeBg,
              fg: AppColors.negative,
              question: 'Combien ai-je dépensé ?',
              detail: a.budget == 0 ? 'Aucun budget défini ce mois-là' : '${pct(a.spent / a.budget)} du budget prévu (${fmt(a.budget)})',
              value: s.mask(fmt(a.spent)),
              valueColor: AppColors.negative,
            ),
            const SizedBox(height: 12),
            _Question(
              icon: AppIcons.wallet,
              bg: AppColors.tealSoft,
              fg: AppColors.teal,
              question: 'Combien me reste-t-il ?',
              detail: 'dont ${fmt(a.saved)} déjà mis en épargne',
              value: s.mask(fmt(a.balance)),
              valueColor: AppColors.ink,
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Où est-ce que je dépense le plus ?',
                    style: ts(12, weight: FontWeight.w600, color: AppColors.muted),
                  ),
                  const SizedBox(height: 10),
                  Semantics(
                    label: parts.map((p) => '${p.$1} ${pct(p.$2)}').join(', '),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: SizedBox(
                        height: 12,
                        child: Row(
                          children: [
                            for (var i = 0; i < parts.length; i++) ...[
                              if (i > 0) const SizedBox(width: 2),
                              Expanded(
                                flex: (parts[i].$2 * 1000).round(),
                                child: Container(height: 12, color: _splitColors[i]),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 6,
                    children: [
                      for (var i = 0; i < parts.length; i++)
                        SizedBox(
                          width: 140,
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(color: _splitColors[i], borderRadius: BorderRadius.circular(2)),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '${parts[i].$1} ${pct(parts[i].$2)}',
                                  overflow: TextOverflow.ellipsis,
                                  style: ts(12, color: AppColors.slate, tabular: true),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Est-ce que je respecte mon budget ?',
                          style: ts(12, weight: FontWeight.w600, color: AppColors.muted),
                        ),
                      ),
                      Text('${a.respectedCount} / ${a.cappedCount}', style: ts(14, weight: FontWeight.w800, tabular: true)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (var i = 0; i < a.cappedCount; i++) ...[
                        if (i > 0) const SizedBox(width: 4),
                        Expanded(
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(color: i < a.respectedCount ? AppColors.ok : AppColors.over, borderRadius: BorderRadius.circular(4)),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (overs.isEmpty)
                    Text('Aucun dépassement ce mois-là. Bravo !', style: ts(13, color: AppColors.slate))
                  else
                    Text.rich(
                      TextSpan(
                        style: ts(13, color: AppColors.slate, height: 1.45, tabular: true),
                        children: [
                          const TextSpan(text: 'Dépassements : '),
                          for (var i = 0; i < overs.length; i++) ...[
                            if (i > 0) TextSpan(text: i == overs.length - 1 ? ' et ' : ', '),
                            TextSpan(
                              text: '${_label(s, overs[i])} +${fmt((a.spentByCategory[overs[i]] ?? 0) - (a.caps[overs[i]] ?? 0))}',
                              style: ts(13, weight: FontWeight.w700, color: AppColors.negative, tabular: true),
                            ),
                          ],
                          const TextSpan(text: ' FCFA.'),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(20)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const AppIcon(AppIcons.bulb, size: 16, color: AppColors.tealInk),
                      const SizedBox(width: 8),
                      Text(
                        'Comment puis-je m’améliorer ?',
                        style: ts(12, weight: FontWeight.w700, color: AppColors.tealInk),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  for (final t in tips)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('•  ', style: ts(13, color: AppColors.tealInk, height: 1.45)),
                          Expanded(
                            child: Text(t, style: ts(13, color: AppColors.tealInk, height: 1.45)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: 'Voir mon budget ${s.ofMonth(s.month)}', onTap: () => openTarget(context, Routes.budgets)),
          ],
        ),
      ),
    );
  }

  static String _label(AppState s, String id) => switch (id) {
    'logement' => 'Logement',
    'comm' => 'Communication',
    'autre' => 'Autres',
    _ => s.category(id).name,
  };
}

class _Question extends StatelessWidget {
  const _Question({required this.icon, required this.bg, required this.fg, required this.question, required this.detail, required this.value, required this.valueColor});
  final String icon;
  final Color bg;
  final Color fg;
  final String question;
  final String detail;
  final String value;
  final Color valueColor;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        IconTile(icon: icon, bg: bg, fg: fg, size: 36, radius: 11, iconSize: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                question,
                style: ts(12, weight: FontWeight.w600, color: AppColors.muted),
              ),
              const SizedBox(height: 2),
              Text(detail, style: ts(12, color: AppColors.slate, tabular: true)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          value,
          style: ts(16, weight: FontWeight.w800, color: valueColor, tabular: true),
        ),
      ],
    ),
  );
}

/// Shown before the first month is closed.
class _NoReport extends StatelessWidget {
  const _NoReport();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const BackHeader(title: 'Bilan du mois'),
            const SizedBox(height: 40),
            const Center(
              child: IconTile(icon: AppIcons.doc, bg: AppColors.tealSoft, fg: AppColors.teal, size: 64, radius: 20, iconSize: 28),
            ),
            const SizedBox(height: 16),
            Text(
              'Pas encore de bilan',
              textAlign: TextAlign.center,
              style: ts(18, weight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Votre premier bilan sera prêt le 1er du mois prochain, avec les réponses aux 6 questions sur votre mois.',
              textAlign: TextAlign.center,
              style: ts(14, color: AppColors.muted, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}
