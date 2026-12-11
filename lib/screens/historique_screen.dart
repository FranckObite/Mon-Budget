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
import 'accueil_screen.dart';

enum _TypeFilter { all, expense, income }

/// Opens the history on one category and/or one month (long press on a
/// budget line).
class HistoryFilter {
  const HistoryFilter({this.categoryId, this.year, this.month});
  final String? categoryId;
  final int? year;
  final int? month;
}

/// 7 · Historique — toutes les opérations du mois (spec 3.5 « Historique financier »).
class HistoriqueScreen extends StatefulWidget {
  const HistoriqueScreen({super.key, this.filter});

  /// Category pre-selected and month shown (default: all, current month).
  final HistoryFilter? filter;

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  _TypeFilter _type = _TypeFilter.all;
  late String? _categoryId = widget.filter?.categoryId;

  /// Subcategory filter inside the chosen category ([_withoutSub]: operations
  /// without one); null: all.
  String? _subFilter;
  static const _withoutSub = '';
  String _query = '';

  Future<void> _pickCategory(AppState s) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            ListTile(
              title: Text(context.l10n.allCategories, style: ts(15, weight: FontWeight.w700)),
              onTap: () => Navigator.pop(context, ''),
            ),
            for (final c in [...s.expenseCategories, ...s.incomeCategories])
              ListTile(
                leading: IconTile.category(c, size: 36, radius: 11, iconSize: 18),
                title: Text(c.name, style: ts(14, weight: FontWeight.w600)),
                trailing: c.id == _categoryId ? const AppIcon(AppIcons.check, size: 18, color: AppColors.teal, strokeWidth: 2.2) : null,
                onTap: () => Navigator.pop(context, c.id),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        _categoryId = picked.isEmpty ? null : picked;
        _subFilter = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    final q = _query.trim().toLowerCase();
    final y = widget.filter?.year ?? s.year;
    final m = widget.filter?.month ?? s.month;
    final monthTxs = s.monthTransactions(y, m);
    final income = monthTxs.where((t) => !t.isExpense).fold(0, (a, t) => a + t.amount);
    final expense = monthTxs.where((t) => t.isExpense).fold(0, (a, t) => a + t.amount);
    final txs = monthTxs.where((t) {
      if (_type == _TypeFilter.expense && !t.isExpense) return false;
      if (_type == _TypeFilter.income && t.isExpense) return false;
      if (_categoryId != null && t.categoryId != _categoryId) return false;
      if (_subFilter != null && (s.subcategory(t.subcategoryId)?.id ?? _withoutSub) != _subFilter) return false;
      if (q.isNotEmpty) {
        final hay = '${t.label} ${t.note} ${s.category(t.categoryId).name} ${s.subcategory(t.subcategoryId)?.name ?? ''}'.toLowerCase();
        if (!hay.contains(q)) return false;
      }
      return true;
    }).toList();
    // Subcategories of the chosen category: filter chips and breakdown.
    final cat = _categoryId == null ? null : s.category(_categoryId!);
    final catTxs = cat == null ? const <Transaction>[] : monthTxs.where((t) => t.categoryId == cat.id).toList();
    final split = s.subcategorySplit(catTxs);
    final subs = cat == null ? const <Subcategory>[] : s.subcategoriesOf(cat.id, withArchived: true).where((x) => !x.archived || catTxs.any((t) => t.subcategoryId == x.id)).toList();
    final showSplit = split.any((e) => e.$1 != null);
    final days = <DateTime, List<Transaction>>{};
    for (final t in txs) {
      (days[dayOnly(t.date)] ??= []).add(t);
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        // Title, search, filters and the month summary stay in place; only
        // the operations scroll.
        child: FixedHeader(
          header: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BackHeader(
                  title: l.history,
                  trailing: SquareIconButton(icon: AppIcons.download, label: l.exportCsv, onTap: () => Navigator.of(context).pushNamed(Routes.export)),
                ),
                const SizedBox(height: 14),
                Container(
                  height: 46,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      const AppIcon(AppIcons.search, size: 18, color: AppColors.muted),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          style: ts(14),
                          onChanged: (v) => setState(() => _query = v),
                          textInputAction: TextInputAction.search,
                          decoration: InputDecoration(
                            isCollapsed: true,
                            border: InputBorder.none,
                            hintText: l.searchHint,
                            hintStyle: ts(14, color: const Color(0xFF7A8799)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            PillChip(label: l.filterEverything, height: 38, selected: _type == _TypeFilter.all, onTap: () => setState(() => _type = _TypeFilter.all)),
                            const SizedBox(width: 8),
                            PillChip(label: l.homeExpenses, height: 38, selected: _type == _TypeFilter.expense, onTap: () => setState(() => _type = _TypeFilter.expense)),
                            const SizedBox(width: 8),
                            PillChip(label: l.homeIncome, height: 38, selected: _type == _TypeFilter.income, onTap: () => setState(() => _type = _TypeFilter.income)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    PillChip(
                      label: _categoryId == null ? l.category : s.category(_categoryId!).shortLabel,
                      height: 38,
                      selected: _categoryId != null,
                      trailing: AppIcon(AppIcons.chevronDown, size: 14, strokeWidth: 2, color: _categoryId != null ? Colors.white : AppColors.slate),
                      onTap: () => _pickCategory(s),
                    ),
                  ],
                ),
                if (subs.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final (id, label) in [(null, l.subAll), for (final x in subs) (x.id, x.name), (_withoutSub, l.subWithout)]) ...[
                          PillChip(label: label, height: 34, radius: 10, selected: _subFilter == id, activeColor: AppColors.teal, onTap: () => setState(() => _subFilter = id)),
                          const SizedBox(width: 6),
                        ],
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                  decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(22)),
                  child: Column(
                    children: [
                      Text(
                        monthLabel(y, m),
                        style: ts(15, weight: FontWeight.w700, color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _SummaryCell(label: l.homeIncome, value: s.mask(fmtSigned(income)), color: AppColors.heroBar),
                          _SummaryCell(label: l.homeExpenses, value: s.mask(fmtSigned(-expense)), color: const Color(0xFFFFB4A6)),
                          _SummaryCell(label: l.balance, value: s.mask(fmtSigned(income - expense)), color: Colors.white),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
            children: [
              if (showSplit && cat != null) ...[SubcategorySplitCard(category: cat, split: split, mask: s.mask), const SizedBox(height: 14)],
              if (days.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    l.noSearchResult,
                    textAlign: TextAlign.center,
                    style: ts(14, color: AppColors.muted),
                  ),
                ),
              for (final e in days.entries) ...[
                AppCard(
                  radius: 22,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                dayHeading(e.key, s.now),
                                style: ts(12, weight: FontWeight.w600, color: AppColors.muted),
                              ),
                            ),
                            Text(
                              s.maskMoney(e.value.fold(0, (a, t) => a + t.signed), signed: true),
                              style: ts(12, weight: FontWeight.w600, color: AppColors.muted, tabular: true),
                            ),
                          ],
                        ),
                      ),
                      for (final t in e.value) TransactionRow(t, compact: true),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// How the month's operations of [category] split between its subcategories.
class _SummaryCell extends StatelessWidget {
  const _SummaryCell({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(label, style: ts(11, color: AppColors.heroMuted)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: ts(14, weight: FontWeight.w700, color: color, tabular: true),
          ),
        ),
      ],
    ),
  );
}
