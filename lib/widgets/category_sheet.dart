import 'package:flutter/material.dart';

import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import 'common.dart';

/// Opens the « Nouvelle catégorie » form. Resolves to the created category,
/// or null if the user closed the sheet.
Future<Category?> showNewCategorySheet(BuildContext context, {TxType type = TxType.expense, bool lockType = false}) => showModalBottomSheet<Category>(
  context: context,
  isScrollControlled: true,
  backgroundColor: AppColors.surface,
  showDragHandle: true,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  builder: (_) => SafeArea(top: false, child: _NewCategorySheet(type: type, lockType: lockType)),
);

/// Opens the same form to rename [category] or change its look. A confirmation
/// dialog is shown before saving. Resolves to the updated category, or null.
Future<Category?> showEditCategorySheet(BuildContext context, Category category) => showModalBottomSheet<Category>(
  context: context,
  isScrollControlled: true,
  backgroundColor: AppColors.surface,
  showDragHandle: true,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  builder: (_) => SafeArea(top: false, child: _NewCategorySheet(type: category.type, lockType: true, editing: category)),
);

class _NewCategorySheet extends StatefulWidget {
  const _NewCategorySheet({required this.type, required this.lockType, this.editing});

  final TxType type;

  /// Category being modified (null when creating one).
  final Category? editing;

  /// Hides the Dépense / Revenu switch (e.g. from the budget screen: expenses only).
  final bool lockType;

  @override
  State<_NewCategorySheet> createState() => _NewCategorySheetState();
}

class _NewCategorySheetState extends State<_NewCategorySheet> {
  late final _name = TextEditingController(text: widget.editing?.name ?? '');
  late TxType _type = widget.type;
  late String _icon = widget.editing?.iconKey ?? 'users';
  late String _color = widget.editing?.colorKey ?? 'violet';
  String? _error;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final s = AppScope.read(context);
    final editing = widget.editing;
    final problem = s.categoryNameProblem(_name.text, _type, renaming: editing?.id);
    if (problem != null) return setState(() => _error = problem);
    if (editing != null) {
      _confirmEdit(editing);
      return;
    }
    final c = s.addCategory(name: _name.text, type: _type, icon: _icon, color: _color);
    Navigator.of(context).pop(c);
  }

  /// Asks for confirmation, then applies the rename / new look.
  Future<void> _confirmEdit(Category old) async {
    final name = _name.text.trim();
    final renamed = name != old.name;
    if (!renamed && _icon == old.iconKey && _color == old.colorKey) {
      Navigator.of(context).pop();
      return;
    }
    final s = AppScope.read(context);
    final uses = s.usesOf(old.id);
    final l = context.l10n;
    final ops = uses == 0 ? l.catOpsNone : l.catOpsFollow(uses);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(renamed ? l.catRenameTitle : l.catSaveChangesTitle, style: ts(17, weight: FontWeight.w700)),
        content: Text.rich(
          TextSpan(
            style: ts(14, color: AppColors.slate, height: 1.45),
            children: [
              if (renamed) ...[
                TextSpan(text: l.catRenameOpen),
                TextSpan(text: old.name, style: ts(14, weight: FontWeight.w700, color: AppColors.ink)),
                TextSpan(text: l.catRenameMiddle),
                TextSpan(text: name, style: ts(14, weight: FontWeight.w700, color: AppColors.ink)),
                TextSpan(text: l.catRenameClose),
              ] else
                TextSpan(text: l.catNewLook),
              TextSpan(text: ops),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel, style: ts(14, weight: FontWeight.w600, color: AppColors.slate)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(renamed ? l.rename : l.save, style: ts(14, weight: FontWeight.w700, color: AppColors.teal)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final c = s.updateCategory(old.id, name: name, icon: _icon, color: _color);
    if (c == null) return setState(() => _error = s.categoryNameProblem(name, _type, renaming: old.id) ?? l.catEditFailed);
    Navigator.of(context).pop(c);
  }

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = Catalog.categoryColors[_color]!;
    final name = _name.text.trim();
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.editing == null ? l.catNewTitle : l.catEditTitle, style: ts(20, weight: FontWeight.w800)),
            const SizedBox(height: 14),
            if (!widget.lockType) ...[
              Segmented<TxType>(
                items: [(TxType.expense, l.expense), (TxType.income, l.income)],
                value: _type,
                selectedColor: _type == TxType.expense ? AppColors.navy : AppColors.positive,
                onChanged: (v) => setState(() {
                  _type = v;
                  _error = null;
                }),
              ),
              const SizedBox(height: 14),
            ],
            FieldLabel(l.catNameLabel),
            TextField(
              controller: _name,
              style: ts(15),
              maxLength: 24,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: fieldDecoration(l.catNameHint).copyWith(counterText: ''),
            ),
            const SizedBox(height: 14),
            FieldLabel(l.catIconLabel),
            GridView.count(
              crossAxisCount: 6,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              children: [
                for (final e in Catalog.categoryIcons.entries)
                  _Choice(
                    label: Catalog.iconLabel(e.key),
                    selected: e.key == _icon,
                    onTap: () => setState(() => _icon = e.key),
                    bg: e.key == _icon ? bg : AppColors.background,
                    border: e.key == _icon ? fg : Colors.transparent,
                    radius: 12,
                    child: AppIcon(e.value, size: 20, color: e.key == _icon ? fg : AppColors.slate),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            FieldLabel(l.catColorLabel),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final e in Catalog.categoryColors.entries)
                  SizedBox(
                    width: 38,
                    height: 38,
                    child: _Choice(
                      label: Catalog.colorLabel(e.key),
                      selected: e.key == _color,
                      onTap: () => setState(() => _color = e.key),
                      bg: e.value.$1,
                      border: e.key == _color ? e.value.$2 : Colors.transparent,
                      radius: 19,
                      child: Container(width: 16, height: 16, decoration: BoxDecoration(color: e.value.$2, shape: BoxShape.circle)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  IconTile(icon: Catalog.categoryIcons[_icon]!, bg: bg, fg: fg),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name.isEmpty ? l.catNameLabel : name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15, weight: FontWeight.w700, color: name.isEmpty ? AppColors.muted : AppColors.ink)),
                        Text(l.catPreview(_type == TxType.expense ? l.expense : l.income), style: ts(12, color: AppColors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: ts(12, weight: FontWeight.w600, color: AppColors.negative)),
            ],
            const SizedBox(height: 18),
            PrimaryButton(label: widget.editing == null ? l.catCreate : l.save, icon: AppIcons.check, onTap: _save),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.onTap, required this.bg, required this.border, required this.radius, required this.child});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color bg;
  final Color border;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: border, width: 2),
          ),
          child: child,
        ),
      ),
    );
  }
}
