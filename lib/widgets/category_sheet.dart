import 'package:flutter/material.dart';

import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import 'common.dart';

/// Opens the « Nouvelle catégorie » form. Resolves to the created category,
/// or null if the user closed the sheet.
Future<Category?> showNewCategorySheet(BuildContext context, {TxType type = TxType.expense, bool lockType = false}) => showModalBottomSheet<Category>(
  context: context,
  isScrollControlled: true,
  backgroundColor: AppColors.surface,
  showDragHandle: true,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  builder: (_) => _NewCategorySheet(type: type, lockType: lockType),
);

class _NewCategorySheet extends StatefulWidget {
  const _NewCategorySheet({required this.type, required this.lockType});

  final TxType type;

  /// Hides the Dépense / Revenu switch (e.g. from the budget screen: expenses only).
  final bool lockType;

  @override
  State<_NewCategorySheet> createState() => _NewCategorySheetState();
}

class _NewCategorySheetState extends State<_NewCategorySheet> {
  final _name = TextEditingController();
  late TxType _type = widget.type;
  String _icon = 'users';
  String _color = 'violet';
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
    final problem = s.categoryNameProblem(_name.text, _type);
    if (problem != null) return setState(() => _error = problem);
    final c = s.addCategory(name: _name.text, type: _type, icon: _icon, color: _color);
    Navigator.of(context).pop(c);
  }

  @override
  Widget build(BuildContext context) {
    final (_, bg, fg) = Catalog.categoryColors[_color]!;
    final name = _name.text.trim();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Nouvelle catégorie', style: ts(20, weight: FontWeight.w800)),
            const SizedBox(height: 14),
            if (!widget.lockType) ...[
              Segmented<TxType>(
                items: const [(TxType.expense, 'Dépense'), (TxType.income, 'Revenu')],
                value: _type,
                selectedColor: _type == TxType.expense ? AppColors.navy : AppColors.positive,
                onChanged: (v) => setState(() {
                  _type = v;
                  _error = null;
                }),
              ),
              const SizedBox(height: 14),
            ],
            const FieldLabel('Nom de la catégorie'),
            TextField(
              controller: _name,
              style: ts(15),
              maxLength: 24,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: fieldDecoration('ex. Tontine, Scolarité, Famille').copyWith(counterText: ''),
            ),
            const SizedBox(height: 14),
            const FieldLabel('Icône'),
            GridView.count(
              crossAxisCount: 6,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              children: [
                for (final e in Catalog.categoryIcons.entries)
                  _Choice(
                    label: e.value.$1,
                    selected: e.key == _icon,
                    onTap: () => setState(() => _icon = e.key),
                    bg: e.key == _icon ? bg : AppColors.background,
                    border: e.key == _icon ? fg : Colors.transparent,
                    radius: 12,
                    child: AppIcon(e.value.$2, size: 20, color: e.key == _icon ? fg : AppColors.slate),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            const FieldLabel('Couleur'),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final e in Catalog.categoryColors.entries)
                  SizedBox(
                    width: 38,
                    height: 38,
                    child: _Choice(
                      label: e.value.$1,
                      selected: e.key == _color,
                      onTap: () => setState(() => _color = e.key),
                      bg: e.value.$2,
                      border: e.key == _color ? e.value.$3 : Colors.transparent,
                      radius: 19,
                      child: Container(width: 16, height: 16, decoration: BoxDecoration(color: e.value.$3, shape: BoxShape.circle)),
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
                  IconTile(icon: Catalog.categoryIcons[_icon]!.$2, bg: bg, fg: fg),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name.isEmpty ? 'Nom de la catégorie' : name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15, weight: FontWeight.w700, color: name.isEmpty ? AppColors.muted : AppColors.ink)),
                        Text('Aperçu · ${_type == TxType.expense ? 'Dépense' : 'Revenu'}', style: ts(12, color: AppColors.muted)),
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
            PrimaryButton(label: 'Créer la catégorie', icon: AppIcons.check, onTap: _save),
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
