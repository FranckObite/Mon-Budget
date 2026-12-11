import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../l10n/l10n.dart';
import '../data/models.dart';
import '../widgets/common.dart';
import '../widgets/subcategory_sheet.dart';

const _sliceColors = [AppColors.navy, AppColors.ok, AppColors.warn70, Color(0xFF5D7CA6), AppColors.chartIdle];

/// 5 · Statistiques — évolution, répartition, revenus vs dépenses, dépassements (spec 3.5).
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  StatsPeriod _period = StatsPeriod.month;

  /// Legend line of the donut.
  Widget _legendRow(StatsData d, int i) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.5),
    child: Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: _sliceColors[i], borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            d.slices[i].name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: ts(13, color: AppColors.slate),
          ),
        ),
        Text(pct(d.slices[i].ratio), style: ts(13, weight: FontWeight.w700, tabular: true)),
      ],
    ),
  );

  /// One category with subcategories: opens its breakdown for the period.
  Widget _subcategoryRow(BuildContext context, AppState s, StatsData d, Category c, int amount) {
    final l = context.l10n;
    final count = s.statsSubcategorySplit(_period, c.id).where((e) => e.$1 != null).length;
    return Semantics(
      button: true,
      hint: l.subSplitTitle(c.name),
      child: InkWell(
        key: Key('sub-split-${c.id}'),
        borderRadius: BorderRadius.circular(10),
        onTap: () => showSubcategorySplitSheet(context, category: c, split: s.statsSubcategorySplit(_period, c.id), caption: d.caption),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              IconTile.category(c, size: 32, radius: 10, iconSize: 16),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: ts(13, weight: FontWeight.w600),
                    ),
                    Text(l.statsSubCount(count), style: ts(11.5, color: AppColors.muted)),
                  ],
                ),
              ),
              Text(s.maskMoney(amount), style: ts(13, weight: FontWeight.w700, tabular: true)),
              const SizedBox(width: 4),
              const AppIcon(AppIcons.chevronRight, size: 16, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    final d = s.stats(_period);
    final subs = s.statsSubcategorized(_period);
    final solde = d.income - d.expense;
    final maxFlow = math.max(1, math.max(d.income, d.expense));

    return PageScroll(
      // Title and the Semaine / Mois / Année tabs stay in place.
      header: [
        PageTitle(
          l.statistics,
          action: SquareIconButton(icon: AppIcons.download, label: l.exportAndArchives, onTap: () => Navigator.of(context).pushNamed(Routes.export)),
        ),
        Segmented<StatsPeriod>(
          items: [(StatsPeriod.week, l.periodWeek), (StatsPeriod.month, l.periodMonth), (StatsPeriod.year, l.periodYear)],
          value: _period,
          bg: AppColors.segmentBg,
          onChanged: (p) => setState(() => _period = p),
        ),
      ],
      children: [
        AppCard(
          radius: 24,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.caption,
                          style: ts(13, weight: FontWeight.w500, color: AppColors.muted),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Amount(s.mask(fmt(d.total)), size: 30, unitSize: 14, letterSpacing: -0.8)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: d.deltaUp ? const Color(0xFFFDE8E4) : AppColors.positiveBg, borderRadius: BorderRadius.circular(999)),
                    child: Text(
                      d.delta,
                      style: ts(12, weight: FontWeight.w700, color: d.deltaUp ? const Color(0xFF9B1C14) : const Color(0xFF0B5E49), tabular: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _BarChart(bars: d.bars, hidden: s.hideAmounts),
              const SizedBox(height: 12),
              Text(d.chartNote, style: ts(12, color: AppColors.muted)),
            ],
          ),
        ),
        AppCard(
          radius: 24,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.incomeVsExpenses, style: ts(16, weight: FontWeight.w700)),
              const SizedBox(height: 14),
              _FlowBar(label: l.homeIncome, value: s.maskMoney(d.income, signed: true), color: AppColors.positive, fill: AppColors.ok, ratio: d.income / maxFlow),
              const SizedBox(height: 10),
              _FlowBar(label: l.homeExpenses, value: s.maskMoney(-d.expense, signed: true), color: AppColors.negative, fill: AppColors.over, ratio: d.expense / maxFlow),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: AppColors.hairline),
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l.periodBalance,
                      style: ts(13, weight: FontWeight.w600, color: AppColors.muted),
                    ),
                  ),
                  Text(
                    s.maskMoney(solde, signed: true),
                    style: ts(17, weight: FontWeight.w800, color: solde < 0 ? AppColors.negative : AppColors.positive, tabular: true),
                  ),
                ],
              ),
            ],
          ),
        ),
        AppCard(
          radius: 24,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.byCategory, style: ts(16, weight: FontWeight.w700)),
              const SizedBox(height: 14),
              if (d.slices.isEmpty)
                Text(l.noExpenseInPeriod, style: ts(13, color: AppColors.muted))
              else
                Row(
                  children: [
                    Semantics(
                      label: d.slices.map((x) => '${x.name} ${pct(x.ratio)}').join(', '),
                      child: CustomPaint(size: const Size(120, 120), painter: _DonutPainter(d.slices)),
                    ),
                    const SizedBox(width: 18),
                    Expanded(child: Column(children: [for (var i = 0; i < d.slices.length; i++) _legendRow(d, i)])),
                  ],
                ),
              if (subs.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Divider(height: 1, color: AppColors.hairline),
                const SizedBox(height: 12),
                Text(
                  l.statsBySubcategory,
                  style: ts(13, weight: FontWeight.w700, color: AppColors.slate),
                ),
                const SizedBox(height: 2),
                for (final (c, amount) in subs) _subcategoryRow(context, s, d, c, amount),
              ],
            ],
          ),
        ),
        AppCard(
          radius: 24,
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(l.budgetOverruns, style: ts(16, weight: FontWeight.w700)),
                  ),
                  TextButton(
                    onPressed: () => openTarget(context, Routes.budgets),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(44, 36)),
                    child: Text(
                      l.navBudgets,
                      style: ts(13, weight: FontWeight.w600, color: AppColors.teal),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (d.overs.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(l.noBudgetAlert, style: ts(13, color: AppColors.muted)),
                ),
              for (final o in d.overs)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: AppColors.hairline)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(color: levelColor(o.level), shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(o.name, style: ts(14, weight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text(s.mask(o.detail), style: ts(12, color: AppColors.muted, tabular: true)),
                          ],
                        ),
                      ),
                      Text(
                        o.badge,
                        style: ts(14, weight: FontWeight.w800, color: levelTextColor(o.level), tabular: true),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        InsightCard(d.insight),
        LinkCard(
          icon: const IconTile(icon: AppIcons.history, bg: Color(0xFFE4EAF5), fg: AppColors.navy, size: 40, radius: 12),
          title: l.financialHistory,
          subtitle: l.financialHistorySub,
          onTap: () => Navigator.of(context).pushNamed(Routes.historique),
        ),
      ],
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({required this.bars, required this.hidden});
  final List<ChartBar> bars;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final max = bars.fold(1, (a, b) => math.max(a, b.value));
    return Semantics(
      label: bars.map((b) => '${b.label} ${money(b.value)}').join(', '),
      child: SizedBox(
        height: 150,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < bars.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        i == bars.length - 1 && !hidden ? fmtShort(bars[i].value) : '',
                        style: ts(11, weight: FontWeight.w700, color: AppColors.navy, tabular: true),
                      ),
                      const SizedBox(height: 6),
                      TweenAnimationBuilder<double>(
                        tween: Tween(end: math.max(4, bars[i].value / max * 104)),
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeOutCubic,
                        builder: (_, h, _) => Container(
                          height: h,
                          constraints: const BoxConstraints(maxWidth: 34),
                          decoration: BoxDecoration(color: i == bars.length - 1 ? AppColors.navy : AppColors.chartIdle, borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        bars[i].label,
                        style: ts(11, weight: FontWeight.w600, color: AppColors.muted),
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

class _FlowBar extends StatelessWidget {
  const _FlowBar({required this.label, required this.value, required this.color, required this.fill, required this.ratio});
  final String label;
  final String value;
  final Color color;
  final Color fill;
  final double ratio;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: Text(label, style: ts(13, color: AppColors.slate)),
          ),
          Text(
            value,
            style: ts(13, weight: FontWeight.w700, color: color, tabular: true),
          ),
        ],
      ),
      const SizedBox(height: 6),
      ProgressTrack(value: ratio, color: fill, height: 10, trackColor: AppColors.hairline),
    ],
  );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.slices);
  final List<Slice> slices;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: 44);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16;
    canvas.drawArc(rect, 0, 2 * math.pi, false, p..color = AppColors.hairline);
    var start = -math.pi / 2;
    const gap = 0.045;
    for (var i = 0; i < slices.length; i++) {
      final sweep = 2 * math.pi * slices[i].ratio;
      canvas.drawArc(rect, start, math.max(0, sweep - gap), false, p..color = _sliceColors[i]);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.slices != slices;
}
