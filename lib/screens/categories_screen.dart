import 'package:flutter/material.dart';

import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/catalog.dart';
import '../data/models.dart';
import '../widgets/category_sheet.dart';
import '../widgets/common.dart';

/// 13 · Mes catégories — personal categories (create, archive, restore) and
/// the base catalog shared by everyone.
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final mine = s.customCategories;
    final active = mine.where((c) => !c.archived).toList();
    final archived = mine.where((c) => c.archived).toList();

    Future<void> create() async {
      final messenger = ScaffoldMessenger.of(context);
      final c = await showNewCategorySheet(context);
      if (c != null) messenger.showSnackBar(SnackBar(content: Text('Catégorie « ${c.name} » créée')));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                children: [
                  const BackHeader(title: 'Mes catégories'),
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
                          child: Text(
                            'Ajoutez vos propres catégories : tontine, scolarité, famille… Elles apparaissent dans la saisie, les budgets et les statistiques.',
                            style: ts(12, color: AppColors.tealInk, height: 1.45),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _Group(
                    title: 'Mes catégories (${active.length})',
                    children: active.isEmpty
                        ? [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Text('Aucune pour le moment. Touchez « Nouvelle catégorie » pour commencer.', style: ts(13, color: AppColors.muted, height: 1.45)),
                            ),
                          ]
                        : [for (final c in active) _CategoryRow(category: c)],
                  ),
                  if (archived.isNotEmpty) _Group(title: 'Archivées · gardées dans l’historique', children: [for (final c in archived) _CategoryRow(category: c)]),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
                    child: Text('Catégories de base · communes à tous', style: ts(13, weight: FontWeight.w700, color: AppColors.muted)),
                  ),
                  AppCard(
                    radius: 22,
                    padding: const EdgeInsets.all(14),
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final c in [...Catalog.expenseCategories, ...Catalog.incomeCategories])
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(999)),
                            child: Text(c.shortLabel, style: ts(12, weight: FontWeight.w600, color: AppColors.slate)),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: PrimaryButton(label: 'Nouvelle catégorie', icon: AppIcons.plus, onTap: create),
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
            child: Text(title, style: ts(13, weight: FontWeight.w700, color: AppColors.muted)),
          ),
          AppCard(
            radius: 22,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Column(
              children: [
                for (var i = 0; i < children.length; i++)
                  DecoratedBox(
                    decoration: BoxDecoration(border: i == children.length - 1 ? null : const Border(bottom: BorderSide(color: AppColors.hairline))),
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
    final sub = '${c.isExpense ? 'Dépense' : 'Revenu'} · ${uses == 0 ? 'aucune opération' : uses == 1 ? '1 opération' : '$uses opérations'}';

    void toggle() {
      final messenger = ScaffoldMessenger.of(context);
      if (c.archived) {
        final problem = s.categoryNameProblem(c.name, c.type);
        if (problem != null) {
          messenger.showSnackBar(SnackBar(content: Text(problem == 'Cette catégorie existe déjà.' ? 'Une catégorie active porte déjà ce nom.' : problem)));
          return;
        }
        s.restoreCategory(c.id);
        messenger.showSnackBar(SnackBar(content: Text('« ${c.name} » est de nouveau proposée')));
      } else {
        s.archiveCategory(c.id);
        messenger.showSnackBar(
          SnackBar(
            content: Text('« ${c.name} » archivée. Ses opérations restent dans l’historique.'),
            action: SnackBarAction(label: 'Annuler', textColor: AppColors.heroBar, onPressed: () => s.restoreCategory(c.id)),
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
                  Text(c.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(15, weight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(sub, style: ts(12, color: AppColors.muted)),
                ],
              ),
            ),
            if (!c.archived)
              IconButton(
                tooltip: 'Renommer ${c.name}',
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final updated = await showEditCategorySheet(context, c);
                  if (updated != null) messenger.showSnackBar(SnackBar(content: Text('Catégorie « ${updated.name} » enregistrée')));
                },
                style: IconButton.styleFrom(minimumSize: const Size(40, 40), backgroundColor: AppColors.background, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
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
              child: Text(c.archived ? 'Restaurer' : 'Archiver', style: ts(13, weight: FontWeight.w700, color: c.archived ? AppColors.teal : AppColors.slate)),
            ),
          ],
        ),
      ),
    );
  }
}
