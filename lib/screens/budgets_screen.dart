import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../l10n/l10n.dart';
import '../widgets/common.dart';
import 'historique_screen.dart';

enum _Filter { all, watch, ok }

/// 3 · Budgets — prévu vs réalisé par catégorie, alertes 70/90/100 % (spec 3.1, 3.6).
class BudgetsScreen extends StatefulWidget {
  const BudgetsScreen({super.key});

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  _Filter _filter = _Filter.all;

  /// 0 = current month, 1 = previous month, ...
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    final viewed = DateTime(s.year, s.month - _offset);
    final archived = _offset == 0 ? null : s.archive(viewed.year, viewed.month);
    final canPrev = s.archive(DateTime(s.year, s.month - _offset - 1).year, DateTime(s.year, s.month - _offset - 1).month) != null;

    final rows = archived == null ? s.budgets : s.archivedBudgets(archived);
    final spent = archived?.spent ?? s.expense;
    final budget = archived?.budget ?? s.globalBudget;
    final ratio = budget == 0 ? 0.0 : spent / budget;
    final sorted = [...rows]
      ..sort((a, b) {
        // Paid fixed charges and the savings line go last: nothing to watch.
        int rank(CategoryBudget x) => x.level == BudgetLevel.fixedPaid || x.category.isSaving ? -1 : 0;
        final r = rank(b).compareTo(rank(a));
        return r != 0 ? r : b.ratio.compareTo(a.ratio);
      });
    final watchCount = rows.where((r) => r.needsAttention).length;
    final visible = switch (_filter) {
      _Filter.all => sorted,
      _Filter.watch => sorted.where((r) => r.needsAttention).toList(),
      _Filter.ok => sorted.where((r) => !r.needsAttention).toList(),
    };
    final last = s.lastClosedMonth;

    return PageScroll(
      // Title, month, summary, filters and column titles stay in place; only
      // the category lines scroll.
      header: [
        PageTitle(
          l.navBudgets,
          action: SquareIconButton(
            icon: AppIcons.plus,
            label: l.setMonthBudget,
            bg: AppColors.navy,
            fg: Colors.white,
            iconSize: 22,
            strokeWidth: 2.2,
            onTap: () => Navigator.of(context).pushNamed(Routes.budgetEdit),
          ),
        ),
        AppCard(
          radius: 16,
          padding: const EdgeInsets.all(4),
          child: Row(
            children: [
              _NavArrow(icon: AppIcons.chevronLeft, label: l.prevMonth, onTap: canPrev ? () => setState(() => _offset++) : null),
              Expanded(
                child: Column(
                  children: [
                    Text(monthLabel(viewed.year, viewed.month), style: ts(15, weight: FontWeight.w700)),
                    const SizedBox(height: 1),
                    Text(
                      archived == null ? l.currentMonth : l.archivedMonth,
                      style: ts(11, weight: FontWeight.w600, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              _NavArrow(icon: AppIcons.chevronRight, label: l.nextMonth, onTap: _offset > 0 ? () => setState(() => _offset--) : null),
            ],
          ),
        ),
        if (archived == null && !s.hasBudget)
          LinkCard(
            bg: AppColors.tealSoft,
            icon: const IconTile(icon: AppIcons.pencil, bg: Colors.white, fg: AppColors.teal, size: 40, radius: 12),
            title: l.setBudgetCardTitle,
            subtitle: l.setBudgetCardSub,
            titleColor: AppColors.tealInk,
            subtitleColor: AppColors.tealInk,
            chevronColor: AppColors.teal,
            onTap: () => Navigator.of(context).pushNamed(Routes.budgetEdit),
          ),
        AppCard(
          radius: 24,
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              _Ring(ratio: ratio),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      archived == null ? l.spentThisMonth : l.spent,
                      style: ts(13, weight: FontWeight.w500, color: AppColors.muted),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Amount(s.mask(fmt(spent)), size: 24, unitSize: 13, letterSpacing: -0.5)),
                    const SizedBox(height: 4),
                    Text(
                      l.ofPlanned(s.maskMoney(budget)),
                      style: ts(13, weight: FontWeight.w600, color: AppColors.muted, tabular: true),
                    ),
                    if (archived == null) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Container(
                            width: 2,
                            height: 14,
                            decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(2)),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(l.dayMarker(pct(s.monthElapsed)), style: ts(12, color: AppColors.slate)),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              PillChip(label: l.filterAll(rows.length), selected: _filter == _Filter.all, onTap: () => setState(() => _filter = _Filter.all)),
              const SizedBox(width: 8),
              PillChip(label: l.filterWatch(watchCount), selected: _filter == _Filter.watch, onTap: () => setState(() => _filter = _Filter.watch)),
              const SizedBox(width: 8),
              PillChip(label: l.filterOk, selected: _filter == _Filter.ok, onTap: () => setState(() => _filter = _Filter.ok)),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.categoryHeader,
                  style: ts(12, weight: FontWeight.w600, color: AppColors.muted),
                ),
              ),
              Text(
                l.inCurrency(AppFormat.currency.symbol),
                style: ts(12, weight: FontWeight.w600, color: AppColors.muted),
              ),
            ],
          ),
        ),
      ],
      children: [
        Column(
          children: [
            if (visible.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(l.noCategoryInFilter, style: ts(14, color: AppColors.muted)),
              ),
            for (final r in visible) ...[
              _BudgetRow(
                row: r,
                marker: archived == null ? s.monthElapsed : null,
                mask: s.mask,
                // Tap: record an operation in this category (current month only).
                onAdd: archived == null ? () => Navigator.of(context).pushNamed(Routes.ajout, arguments: r.category) : null,
                // Long press: the operations of this category for the month shown.
                onHistory: () => Navigator.of(context).pushNamed(
                  Routes.historique,
                  arguments: HistoryFilter(categoryId: r.category.id, year: viewed.year, month: viewed.month),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
        if (last != null)
          LinkCard(
            bg: AppColors.tealSoft,
            icon: const IconTile(icon: AppIcons.doc, bg: Colors.white, fg: AppColors.teal, size: 40, radius: 12),
            title: capitalize(l.reportAvailable(ofMonth(last.month))),
            subtitle: l.categoriesWithinBudget(last.respectedCount, last.cappedCount),
            titleColor: AppColors.tealInk,
            subtitleColor: AppColors.tealInk,
            chevronColor: AppColors.teal,
            onTap: () => Navigator.of(context).pushNamed(Routes.bilan, arguments: last),
          ),
      ],
    );
  }
}

class _NavArrow extends StatelessWidget {
  const _NavArrow({required this.icon, required this.label, required this.onTap});
  final String icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    enabled: onTap != null,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 40,
        child: Center(child: AppIcon(icon, size: 18, strokeWidth: 2, color: onTap == null ? AppColors.chartIdle : AppColors.navy)),
      ),
    ),
  );
}

class _Ring extends StatelessWidget {
  const _Ring({required this.ratio});
  final double ratio;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.ringLabel(pct(ratio)),
    child: SizedBox(
      width: 92,
      height: 92,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(size: const Size(92, 92), painter: _RingPainter(ratio)),
          Text(pct(ratio), style: ts(20, weight: FontWeight.w800, tabular: true)),
        ],
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.ratio);
  final double ratio;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: 38);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, p..color = AppColors.track);
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * ratio.clamp(0, 1), false, p..color = ratio > 1 ? AppColors.over : AppColors.navy);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.ratio != ratio;
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({required this.row, required this.marker, required this.mask, required this.onAdd, required this.onHistory});
  final CategoryBudget row;
  final double? marker;
  final String Function(String) mask;

  /// Null on past months: nothing is recorded in a closed month.
  final VoidCallback? onAdd;
  final VoidCallback onHistory;

  String _status(AppLocalizations l) => switch (row.level) {
    BudgetLevel.fixedPaid => l.statusFixedPaid,
    BudgetLevel.over => l.statusOver(fmt(-row.left)),
    BudgetLevel.warn90 => l.statusWarn90(fmt(row.left)),
    BudgetLevel.warn70 => l.statusWarn70(fmt(row.left)),
    BudgetLevel.ok => l.statusOk(fmt(row.left), pct(row.ratio)),
    BudgetLevel.savingOnTrack => l.statusSavingLeft(fmt(row.left), pct(row.ratio)),
    BudgetLevel.savingDone => row.left < 0 ? l.statusSavingBeyond(fmt(-row.left)) : l.statusSavingDone,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Semantics(
      onTapHint: onAdd == null ? null : l.budgetRowAddHint,
      onLongPressHint: l.budgetRowHistoryHint,
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: onAdd,
        onLongPress: onHistory,
        child: Column(
          children: [
            Row(
              children: [
                IconTile.category(row.category, size: 40, radius: 12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(row.category.name, style: ts(15, weight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        mask(_status(context.l10n)),
                        style: ts(12, weight: FontWeight.w600, color: levelTextColor(row.level), tabular: true),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(mask(fmt(row.spent)), style: ts(14, weight: FontWeight.w700, tabular: true)),
                    Text(
                      context.l10n.ofAmount(mask(fmt(row.cap))),
                      style: ts(12, weight: FontWeight.w500, color: AppColors.muted, tabular: true),
                    ),
                  ],
                ),
                if (onAdd != null) ...[
                  const SizedBox(width: 10),
                  // Discreet sign that the line opens « Nouvelle opération ».
                  Container(
                    width: 26,
                    height: 26,
                    decoration: const BoxDecoration(color: AppColors.fill, shape: BoxShape.circle),
                    child: const Center(child: AppIcon(AppIcons.plus, size: 14, color: AppColors.muted, strokeWidth: 2.2)),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 10),
            ProgressTrack(value: row.ratio, color: levelColor(row.level), marker: marker),
          ],
        ),
      ),
    );
  }
}
