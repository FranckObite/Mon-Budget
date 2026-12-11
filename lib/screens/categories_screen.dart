import 'package:flutter/material.dart';

import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../l10n/l10n.dart';
import '../data/models.dart';
import '../widgets/category_sheet.dart';
import '../widgets/common.dart';
import '../widgets/subcategory_sheet.dart';

/// 13 · Mes catégories — personal categories (create, archive, restore) and
/// the base catalog shared by everyone.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    final mine = s.customCategories;
    final active = mine.where((c) => !c.archived).toList();
    final archived = mine.where((c) => c.archived).toList();

    Future<void> create() async {
      final messenger = ScaffoldMessenger.of(context);
      final c = await showNewCategorySheet(context);
      if (c != null) messenger.showSnackBar(SnackBar(content: Text(l.catCreatedSnack(c.name))));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Title and the intro card stay in place; the lists scroll.
            Expanded(
              child: FixedHeader(
                header: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      BackHeader(title: l.myCategories),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(16)),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const AppIcon(AppIcons.bulb, size: 18, color: AppColors.tealInk),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(l.myCategoriesIntro, style: ts(12, color: AppColors.tealInk, height: 1.45)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                body: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  children: [
                    _Group(
                      title: l.myCategoriesCount(active.length),
                      children: active.isEmpty
                          ? [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Text(l.noCustomYet, style: ts(13, color: AppColors.muted, height: 1.45)),
                              ),
                            ]
                          : [for (final c in active) _CategoryRow(category: c)],
                    ),
                    if (archived.isNotEmpty)
                      _Group(
                        title: l.archivedGroup,
                        children: [for (final c in archived) _CategoryRow(category: c)],
                      ),
                    // Every category (base and personal): tap to manage its subcategories.
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 18, 4, 4),
                      child: Text(
                        l.subSectionTitle,
                        style: ts(13, weight: FontWeight.w700, color: AppColors.muted),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
                      child: Text(l.subSectionHelp, style: ts(12, color: AppColors.muted, height: 1.4)),
                    ),
                    AppCard(
                      radius: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      child: Column(
                        children: [
                          for (final (i, c) in [...s.expenseCategories, ...s.incomeCategories].indexed) ...[
                            if (i > 0) const Divider(height: 1, indent: 60, color: AppColors.hairline),
                            _SubcategoryLink(category: c),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: PrimaryButton(label: l.catNewTitle, icon: AppIcons.plus, onTap: create),
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              title,
              style: ts(13, weight: FontWeight.w700, color: AppColors.muted),
            ),
          ),
          AppCard(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: i == children.length - 1 ? null : const Border(bottom: BorderSide(color: AppColors.hairline)),
                    ),
                    child: children[i],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category});
  final Category category;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.read(context);
    final c = category;
    final uses = s.usesOf(c.id);
    final l = context.l10n;
    final sub = '${c.isExpense ? l.expense : l.income} · ${l.opsCount(uses)}';

    void toggle() {
      final messenger = ScaffoldMessenger.of(context);
      if (c.archived) {
        final problem = s.categoryNameProblem(c.name, c.type);
        if (problem != null) {
          messenger.showSnackBar(SnackBar(content: Text(problem == l.errCategoryExists ? l.activeNameTaken : problem)));
          return;
        }
        s.restoreCategory(c.id);
        messenger.showSnackBar(SnackBar(content: Text(l.catRestoredSnack(c.name))));
      } else {
        s.archiveCategory(c.id);
        messenger.showSnackBar(
          SnackBar(
            content: Text(l.catArchivedSnack(c.name)),
            action: SnackBarAction(label: l.cancel, textColor: AppColors.heroBar, onPressed: () => s.restoreCategory(c.id)),
          ),
        );
      }
    }

    return Opacity(
      opacity: c.archived ? 0.7 : 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            IconTile.category(c, size: 40, radius: 12),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(15, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(sub, style: ts(12, color: AppColors.muted)),
                ],
              ),
            ),
            if (!c.archived)
              IconButton(
                tooltip: l.renameNamed(c.name),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final updated = await showEditCategorySheet(context, c);
                  if (updated != null) messenger.showSnackBar(SnackBar(content: Text(l.catSavedSnack(updated.name))));
                },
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
                c.archived ? l.restore : l.archive,
                style: ts(13, weight: FontWeight.w700, color: c.archived ? AppColors.teal : AppColors.slate),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A category and its subcategories; opens the sheet to manage them.
class _SubcategoryLink extends StatelessWidget {
  const _SubcategoryLink({required this.category});
  final Category category;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    final subs = s.subcategoriesOf(category.id);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => showSubcategorySheet(context, category),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          children: [
            IconTile.category(category, size: 38, radius: 11, iconSize: 18),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(14, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subs.isEmpty ? l.subCount(0) : subs.map((x) => x.name).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(12, color: subs.isEmpty ? AppColors.muted : AppColors.teal, weight: subs.isEmpty ? FontWeight.w400 : FontWeight.w600),
                  ),
                ],
              ),
            ),
            const AppIcon(AppIcons.chevronRight, size: 16, color: AppColors.muted, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}
