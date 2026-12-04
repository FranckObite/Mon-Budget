import 'package:flutter/material.dart';

import '../app/icons.dart';
import '../app/theme.dart';

/// Bottom bar from the mockups: 4 tabs and a central teal "+" button.
class BottomNav extends StatelessWidget {
  const BottomNav({super.key, required this.index, required this.onTab, required this.onAdd});

  final int index;
  final ValueChanged<int> onTab;
  final VoidCallback onAdd;

  static const _items = [(AppIcons.navHome, 'Accueil'), (AppIcons.navBudgets, 'Budgets'), (AppIcons.navSavings, 'Épargne'), (AppIcons.navStats, 'Stats')];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    Widget tab(int i) {
      final (icon, label) = _items[i];
      final active = i == index;
      final color = active ? AppColors.navy : AppColors.muted;
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          label: label,
          excludeSemantics: true,
          child: InkResponse(
            onTap: () => onTab(i),
            radius: 32,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(icon, size: 24, color: color, strokeWidth: active ? 2 : 1.8),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: ts(11, weight: active ? FontWeight.w700 : FontWeight.w500, color: color),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      height: 78 + bottomInset,
      padding: EdgeInsets.only(bottom: bottomInset, left: 8, right: 8),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.divider)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          tab(0),
          tab(1),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Center(
                child: Semantics(
                  button: true,
                  label: 'Ajouter une opération',
                  excludeSemantics: true,
                  child: Material(
                    color: AppColors.teal,
                    borderRadius: BorderRadius.circular(18),
                    elevation: 0,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: onAdd,
                      child: const SizedBox(
                        width: 56,
                        height: 56,
                        child: Center(child: AppIcon(AppIcons.plus, size: 26, color: Colors.white, strokeWidth: 2.2)),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          tab(2),
          tab(3),
        ],
      ),
    );
  }
}
