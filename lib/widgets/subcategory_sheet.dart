import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import 'common.dart';

/// Asks for a subcategory name (new one in [category], or renaming [renaming]).
/// Resolves to the created / renamed subcategory, or null if cancelled.
Future<Subcategory?> showSubcategoryNameDialog(BuildContext context, Category category, {Subcategory? renaming}) => showDialog<Subcategory>(
  context: context,
  builder: (_) => _NameDialog(category: category, renaming: renaming),
);

/// Lists the subcategories of [category]: add, rename, archive, restore.
Future<void> showSubcategorySheet(BuildContext context, Category category) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: AppColors.surface,
  showDragHandle: true,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  builder: (_) => SafeArea(top: false, child: _SubcategorySheet(category)),
);

/// Subcategory breakdown of [category] for a statistics period.
Future<void> showSubcategorySplitSheet(BuildContext context, {required Category category, required List<(Subcategory?, int)> split, required String caption}) {
  final s = AppScope.read(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 0, 22, 22),
        child: SubcategorySplitCard(category: category, split: split, mask: s.mask, caption: caption, framed: false),
      ),
    ),
  );
}

/// Amount and share of each subcategory of [category].
class SubcategorySplitCard extends StatelessWidget {
  const SubcategorySplitCard({super.key, required this.category, required this.split, required this.mask, this.caption, this.framed = true});
  final Category category;
  final List<(Subcategory?, int)> split;
  final String Function(String) mask;

  /// Shown under the title (e.g. the statistics period).
  final String? caption;

  /// False inside a bottom sheet: no card around the rows.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final total = split.fold(0, (a, e) => a + e.$2);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.subSplitTitle(category.name), style: ts(framed ? 14 : 17, weight: FontWeight.w700)),
        if (caption != null) ...[const SizedBox(height: 2), Text(caption!, style: ts(12, color: AppColors.muted))],
        for (final (x, amount) in split) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  x?.name ?? l.subWithout,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: ts(13, weight: FontWeight.w600, color: x == null ? AppColors.muted : AppColors.ink),
                ),
              ),
              Text(mask(money(amount)), style: ts(13, weight: FontWeight.w700, tabular: true)),
              SizedBox(
                width: 48,
                child: Text(
                  pct(total == 0 ? 0 : amount / total),
                  textAlign: TextAlign.right,
                  style: ts(12, color: AppColors.muted, tabular: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ProgressTrack(value: total == 0 ? 0 : amount / total, color: x == null ? AppColors.fixed : AppColors.teal, height: 6),
        ],
      ],
    );
    return framed ? AppCard(radius: 22, child: body) : body;
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.category, this.renaming});
  final Category category;
  final Subcategory? renaming;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _name = TextEditingController(text: widget.renaming?.name ?? '');
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final s = AppScope.read(context);
    final r = widget.renaming;
    final problem = s.subcategoryNameProblem(widget.category.id, _name.text, renaming: r?.id);
    if (problem != null) return setState(() => _error = problem);
    final x = r == null ? s.addSubcategory(widget.category.id, _name.text) : s.renameSubcategory(r.id, _name.text);
    Navigator.of(context).pop(x);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(widget.renaming == null ? l.subNewTitle(widget.category.name) : l.subRenameTitle, style: ts(17, weight: FontWeight.w700)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 24,
            style: ts(15),
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            onChanged: (_) => setState(() => _error = null),
            decoration: fieldDecoration(l.subNameHint).copyWith(counterText: ''),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: ts(12, weight: FontWeight.w600, color: AppColors.negative),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            l.cancel,
            style: ts(14, weight: FontWeight.w600, color: AppColors.slate),
          ),
        ),
        TextButton(
          onPressed: _save,
          child: Text(
            widget.renaming == null ? l.subAddConfirm : l.save,
            style: ts(14, weight: FontWeight.w700, color: AppColors.teal),
          ),
        ),
      ],
    );
  }
}

class _SubcategorySheet extends StatelessWidget {
  const _SubcategorySheet(this.category);
  final Category category;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    final all = s.subcategoriesOf(category.id, withArchived: true);
    final full = s.subcategoriesOf(category.id).length >= AppState.maxSubcategories;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        children: [
          Row(
            children: [
              IconTile.category(category, size: 40, radius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Text(l.subSheetTitle(category.name), style: ts(18, weight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(l.subSheetHelp, style: ts(13, color: AppColors.muted, height: 1.45)),
          const SizedBox(height: 14),
          if (all.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(l.subNoneYet, style: ts(13, color: AppColors.muted)),
            ),
          for (final x in all) _SubRow(category: category, sub: x),
          const SizedBox(height: 12),
          PrimaryButton(label: l.subAdd, icon: AppIcons.plus, onTap: full ? null : () => showSubcategoryNameDialog(context, category)),
          if (full) ...[
            const SizedBox(height: 8),
            Text(
              l.errSubcategoryLimit(AppState.maxSubcategories),
              textAlign: TextAlign.center,
              style: ts(12, color: AppColors.muted),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubRow extends StatelessWidget {
  const _SubRow({required this.category, required this.sub});
  final Category category;
  final Subcategory sub;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.read(context);
    final l = context.l10n;
    final x = sub;
    void toggle() {
      final messenger = ScaffoldMessenger.of(context);
      if (x.archived) {
        final problem = s.subcategoryNameProblem(category.id, x.name, renaming: x.id);
        if (problem != null || s.subcategoriesOf(category.id).length >= AppState.maxSubcategories) {
          messenger.showSnackBar(SnackBar(content: Text(problem ?? l.errSubcategoryLimit(AppState.maxSubcategories))));
          return;
        }
        s.restoreSubcategory(x.id);
      } else {
        s.archiveSubcategory(x.id);
        messenger.showSnackBar(
          SnackBar(
            content: Text(l.subArchivedSnack(x.name)),
            action: SnackBarAction(label: l.cancel, textColor: AppColors.heroBar, onPressed: () => s.restoreSubcategory(x.id)),
          ),
        );
      }
    }

    return Opacity(
      opacity: x.archived ? 0.6 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    x.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(15, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(x.archived ? '${l.subArchived} · ${l.opsCount(s.usesOfSubcategory(x.id))}' : l.opsCount(s.usesOfSubcategory(x.id)), style: ts(12, color: AppColors.muted)),
                ],
              ),
            ),
            if (!x.archived)
              IconButton(
                tooltip: l.renameNamed(x.name),
                onPressed: () => showSubcategoryNameDialog(context, category, renaming: x),
                style: IconButton.styleFrom(
                  minimumSize: const Size(40, 40),
                  backgroundColor: AppColors.fill,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const AppIcon(AppIcons.pencil, size: 18, color: AppColors.navy),
              ),
            const SizedBox(width: 6),
            OutlinedButton(
              onPressed: toggle,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 40),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                x.archived ? l.restore : l.archive,
                style: ts(13, weight: FontWeight.w700, color: AppColors.navy),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
