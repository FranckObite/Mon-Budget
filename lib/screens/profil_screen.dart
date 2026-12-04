import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/auth_service.dart';
import '../widgets/common.dart';

/// 12 · Profil & paramètres — devise, rappels, synchronisation, hors ligne, sécurité.
class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final pending = s.pendingCount;
    final synced = s.lastSync;
    final minutes = synced == null ? null : s.now.difference(synced).inMinutes;

    void soon(String what) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$what : bientôt disponible')));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const BackHeader(title: 'Profil & paramètres'),
            const SizedBox(height: 14),
            AppCard(
              radius: 22,
              child: Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(color: AppColors.avatarBg, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text(
                      s.initial,
                      style: ts(20, weight: FontWeight.w800, color: AppColors.navy),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.account?.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(17, weight: FontWeight.w700),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          s.account?.email ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => soon('Modification du profil'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      'Modifier',
                      style: ts(13, weight: FontWeight.w700, color: AppColors.navy),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(color: AppColors.tealSoft, borderRadius: BorderRadius.circular(20)),
              child: Row(
                children: [
                  const IconTile(icon: AppIcons.sync, bg: Colors.white, fg: AppColors.teal, size: 40, radius: 12),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pending == 0 && synced != null ? 'Données synchronisées' : 'Synchro en attente',
                          style: ts(14, weight: FontWeight.w700, color: AppColors.tealInk),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pending == 0
                              ? switch (minutes) {
                                  null => 'Connexion au cloud en cours…',
                                  < 1 => 'À jour · à l’instant',
                                  < 60 => 'À jour · il y a $minutes min',
                                  _ => 'À jour · le ${synced!.day}/${synced.month} à ${hhmm(synced)}',
                                }
                              : '$pending opération${pending > 1 ? 's' : ''} saisie${pending > 1 ? 's' : ''} hors ligne',
                          style: ts(12, color: AppColors.tealInk),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    onPressed: pending == 0 && synced != null ? null : s.syncNow,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: Text(
                      'Synchroniser',
                      style: ts(13, weight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            _Section(
              title: 'Préférences',
              rows: [
                _Row.link(AppIcons.money, 'Devise', 'Franc CFA (FCFA / XOF)', () => soon('Choix de la devise')),
                _Row.link(
                  AppIcons.tag,
                  'Mes catégories',
                  switch (s.activeCustomCount) {
                    0 => 'Créer vos propres catégories',
                    1 => '1 catégorie personnelle',
                    final n => '$n catégories personnelles',
                  },
                  () => Navigator.of(context).pushNamed(Routes.categories),
                ),
                _Row.link(AppIcons.calendar, 'Début du mois budgétaire', 'Le 1er de chaque mois', () => soon('Début du mois')),
                _Row.toggle(AppIcons.bell, 'Rappel quotidien', 'Tous les jours à 20:00', s.dailyReminder, s.setDailyReminder),
                _Row.link(
                  AppIcons.warning,
                  'Alertes de budget',
                  s.thresholds.isEmpty ? 'Désactivées' : 'À ${(s.thresholds.toList()..sort()).join(', ')} % d’une catégorie',
                  () => Navigator.of(context).pushNamed(Routes.notifications),
                ),
                _Row.toggle(AppIcons.doc, 'Bilan de fin de mois', 'Envoyé le 1er du mois suivant', s.monthEndReport, s.setMonthEndReport),
              ],
            ),
            _Section(
              title: 'Données',
              rows: [
                _Row.toggle(AppIcons.cloudUp, 'Sauvegarde automatique', 'Copie chiffrée dans le cloud', s.autoBackup, s.setAutoBackup),
                _Row.link(
                  AppIcons.offline,
                  'Mode hors connexion',
                  'Saisie et consultation sans Internet',
                  () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Toujours actif : vos saisies hors ligne sont envoyées dès le retour du réseau.'))),
                ),
                _Row.link(AppIcons.download, 'Export & archives', 'CSV, Excel, PDF · mois archivés', () => Navigator.of(context).pushNamed(Routes.export)),
              ],
            ),
            _Section(
              title: 'Sécurité',
              rows: [
                _Row.toggle(AppIcons.fingerprint, 'Verrouillage de l’app', 'Empreinte ou code PIN à l’ouverture', s.appLock, s.setAppLock),
                _Row.toggle(AppIcons.eye, 'Masquer les montants à l’ouverture', 'Comme le bouton œil de l’accueil', s.hideOnStart, s.setHideOnStart),
                _Row.link(AppIcons.key, 'Changer le mot de passe', 'Recevoir un lien par e-mail', () async {
                  final email = s.account?.email;
                  final messenger = ScaffoldMessenger.of(context);
                  if (s.auth == null || email == null) return soon('Changement de mot de passe');
                  try {
                    await s.auth!.sendPasswordReset(email);
                    messenger.showSnackBar(SnackBar(content: Text('Lien envoyé à $email')));
                  } on AuthFailure catch (e) {
                    messenger.showSnackBar(SnackBar(content: Text(e.message)));
                  }
                }),
              ],
            ),
            const SizedBox(height: 18),
            Material(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  final navigator = Navigator.of(context);
                  HomeShell.tab.value = 0;
                  final auth = s.auth;
                  if (auth == null) {
                    navigator.pushNamedAndRemoveUntil(Routes.connexion, (_) => false);
                  } else {
                    // The sign-out listener in main() returns to the sign-in screen.
                    await auth.signOut();
                  }
                },
                child: SizedBox(
                  height: 52,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AppIcon(AppIcons.logout, size: 18, color: AppColors.negative, strokeWidth: 2),
                      const SizedBox(width: 8),
                      Text(
                        'Se déconnecter',
                        style: ts(15, weight: FontWeight.w700, color: AppColors.negative),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const _About(),
          ],
        ),
      ),
    );
  }
}

class _Row {
  _Row.link(this.icon, this.label, this.sub, VoidCallback this.onTap) : value = null, onChanged = null;
  _Row.toggle(this.icon, this.label, this.sub, bool this.value, ValueChanged<bool> this.onChanged) : onTap = null;

  final String icon;
  final String label;
  final String sub;
  final VoidCallback? onTap;
  final bool? value;
  final ValueChanged<bool>? onChanged;
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.rows});
  final String title;
  final List<_Row> rows;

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
                for (var i = 0; i < rows.length; i++)
                  InkWell(
                    onTap: rows[i].onTap ?? () => rows[i].onChanged!(!rows[i].value!),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 60),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: i == rows.length - 1 ? null : const Border(bottom: BorderSide(color: AppColors.hairline)),
                      ),
                      child: Row(
                        children: [
                          IconTile(icon: rows[i].icon, bg: AppColors.background, fg: AppColors.navy, size: 34, radius: 10, iconSize: 18),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(rows[i].label, style: ts(14, weight: FontWeight.w600)),
                                const SizedBox(height: 2),
                                Text(rows[i].sub, style: ts(12, color: AppColors.muted)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (rows[i].value != null)
                            AppSwitch(value: rows[i].value!, label: rows[i].label, onChanged: rows[i].onChanged!)
                          else
                            const AppIcon(AppIcons.chevronRight, size: 18, color: AppColors.muted, strokeWidth: 2),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// App version (read from the build: pubspec `version`) and copyright.
class _About extends StatelessWidget {
  const _About();

  static final Future<PackageInfo?> _info = PackageInfo.fromPlatform().then<PackageInfo?>((i) => i, onError: (_) => null);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        children: [
          FutureBuilder<PackageInfo?>(
            future: _info,
            builder: (context, snap) {
              final i = snap.data;
              final version = i == null ? '' : ' · version ${i.version}${i.buildNumber.isEmpty ? '' : ' (${i.buildNumber})'}';
              return Text('Mon Budget$version', textAlign: TextAlign.center, style: ts(12, weight: FontWeight.w600, color: AppColors.slate));
            },
          ),
          const SizedBox(height: 4),
          Text(
            '© ${AppScope.of(context).now.year} Obité Franck · Développeur mobile Flutter',
            textAlign: TextAlign.center,
            style: ts(12, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
