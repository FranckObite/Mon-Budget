import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../widgets/common.dart';

enum _Format { csv, xlsx, pdf }

/// 11 · Export & archives (spec 3.7).
///
/// The content is generated for real (CSV/semicolon-separated). Writing the
/// .xlsx / .pdf file and the share sheet need packages (e.g. `excel`, `pdf`,
/// `share_plus`): for now the content is copied to the clipboard.
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  _Format _format = _Format.csv;
  String? _done;

  static const _meta = {
    _Format.csv: ('CSV', 'Transactions', 'Toutes les opérations : date, catégorie, montant, note', AppColors.tealSoft, AppColors.teal),
    _Format.xlsx: ('XLSX', 'Budget prévu / réalisé', 'Plafonds, dépenses réelles et écarts par catégorie (Excel)', AppColors.positiveBg, AppColors.positive),
    _Format.pdf: ('PDF', 'Statistiques mensuelles', 'Graphiques, répartition et bilan du mois', AppColors.negativeBg, AppColors.negative),
  };

  Future<void> _export(AppState s) async {
    final slug = '${monthNames[s.month - 1]}-${s.year}';
    final (content, file) = switch (_format) {
      _Format.csv => (s.transactionsCsv(), 'transactions-$slug.csv'),
      _Format.xlsx => (s.budgetCsv(), 'budget-$slug.xlsx'),
      _Format.pdf => (s.statsCsv(), 'statistiques-$slug.pdf'),
    };
    await Clipboard.setData(ClipboardData(text: content));
    if (!mounted) return;
    setState(() => _done = '$file · ${content.trim().split('\n').length - 1} lignes copiées');
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final archives = s.archives;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const BackHeader(title: 'Export & archives'),
            const SizedBox(height: 14),
            AppCard(
              radius: 16,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const AppIcon(AppIcons.calendar, size: 18),
                  const SizedBox(width: 10),
                  Text(
                    'Période',
                    style: ts(14, weight: FontWeight.w500, color: AppColors.muted),
                  ),
                  const Spacer(),
                  Text(monthLabel(s.year, s.month), style: ts(14, weight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('Que voulez-vous exporter ?', style: ts(16, weight: FontWeight.w700)),
            const SizedBox(height: 10),
            for (final f in _Format.values) ...[
              _FormatCard(
                meta: _meta[f]!,
                selected: _format == f,
                onTap: () => setState(() {
                  _format = f;
                  _done = null;
                }),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 4),
            PrimaryButton(label: 'Exporter en ${_meta[_format]!.$1}', icon: AppIcons.download, onTap: () => _export(s)),
            if (_done != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: AppColors.positiveBg, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      const AppIcon(AppIcons.check, size: 18, color: Color(0xFF0B5E49), strokeWidth: 2.2),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Fichier prêt : $_done',
                          style: ts(13, weight: FontWeight.w600, color: const Color(0xFF0B5E49)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 26),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Text('Mois archivés', style: ts(16, weight: FontWeight.w700)),
                ),
                Text(
                  'Consultation seule',
                  style: ts(12, weight: FontWeight.w600, color: AppColors.muted),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppCard(
              radius: 22,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  for (var i = 0; i < archives.length; i++)
                    InkWell(
                      onTap: () => Navigator.of(context).pushNamed(Routes.bilan, arguments: archives[i]),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          border: i == archives.length - 1 ? null : const Border(bottom: BorderSide(color: AppColors.hairline)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(monthLabel(archives[i].year, archives[i].month), style: ts(14, weight: FontWeight.w700)),
                                  const SizedBox(height: 2),
                                  Text(
                                    archives[i].overCategories.isEmpty ? 'Tous les budgets respectés' : '${archives[i].respectedCount} budgets sur ${archives[i].cappedCount} respectés',
                                    style: ts(12, weight: FontWeight.w600, color: archives[i].respectedCount >= archives[i].cappedCount - 2 ? AppColors.okText : AppColors.warn70Text),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              s.mask(fcfaSigned(archives[i].balance)),
                              style: ts(14, weight: FontWeight.w700, color: AppColors.positive, tabular: true),
                            ),
                            const SizedBox(width: 8),
                            const AppIcon(AppIcons.chevronRight, size: 16, color: AppColors.muted, strokeWidth: 2),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Chaque mois est archivé automatiquement à sa clôture et reste consultable à tout moment.',
              textAlign: TextAlign.center,
              style: ts(12, color: AppColors.muted, height: 1.45),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormatCard extends StatelessWidget {
  const _FormatCard({required this.meta, required this.selected, required this.onTap});
  final (String, String, String, Color, Color) meta;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (ext, title, desc, bg, fg) = meta;
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: AppCard(
        onTap: onTap,
        border: Border.all(color: selected ? AppColors.navy : Colors.transparent, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(AppIcons.file, size: 18, color: fg),
                  Text(
                    ext,
                    style: ts(9, weight: FontWeight.w800, color: fg, letterSpacing: 0.3),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: ts(14, weight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(desc, style: ts(12, color: AppColors.muted, height: 1.4)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: selected ? AppColors.navy : AppColors.chartIdle, width: 2),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Container(
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(color: AppColors.navy, shape: BoxShape.circle),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
