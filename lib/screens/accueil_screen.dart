import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/common.dart';

/// 1 · Accueil — tableau de bord financier (spec 3.4).
class AccueilScreen extends StatelessWidget {
  const AccueilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final watched = s.watched;
    return PageScroll(
      children: [
        _Header(state: s),
        _HeroCard(state: s),
        Row(
          children: [
            Expanded(
              child: _FlowCard(label: 'Revenus', value: s.mask(fmtSigned(s.income)), icon: AppIcons.arrowUpRight, bg: AppColors.positiveBg, fg: AppColors.positive, type: TxType.income),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _FlowCard(label: 'Dépenses', value: s.mask(fmtSigned(-s.expense)), icon: AppIcons.arrowDownLeft, bg: AppColors.negativeBg, fg: AppColors.negative, type: TxType.expense),
            ),
          ],
        ),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              const IconTile(icon: AppIcons.wallet, bg: AppColors.tealSoft, fg: AppColors.teal, size: 40, radius: 12),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Solde disponible',
                      style: ts(13, weight: FontWeight.w500, color: AppColors.muted),
                    ),
                    const SizedBox(height: 2),
                    Text('Revenus − dépenses', style: ts(12, color: AppColors.muted)),
                  ],
                ),
              ),
              Amount(s.mask(fmtSigned(s.balance)), size: 18, unitSize: 12, color: s.balance < 0 ? AppColors.negative : AppColors.ink),
            ],
          ),
        ),
        if (watched.isNotEmpty)
          LinkCard(
            bg: AppColors.alertBg,
            icon: const IconTile(icon: AppIcons.warning, bg: AppColors.alertIconBg, fg: AppColors.alertIcon, size: 40, radius: 12),
            title: watched.length == 1 ? '1 budget à surveiller' : '${watched.length} budgets à surveiller',
            subtitle: watched.map((b) => b.level == BudgetLevel.over ? '${b.category.shortLabel} dépassé' : '${b.category.shortLabel} ${pct(b.ratio)}').join(' · '),
            subtitleColor: AppColors.alertText,
            chevronColor: AppColors.alertIcon,
            onTap: () => openTarget(context, Routes.budgets),
          ),
        _LatestOperations(state: s),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final unread = state.unreadCount;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            label: 'Profil et paramètres',
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () => Navigator.of(context).pushNamed(Routes.profil),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(color: AppColors.avatarBg, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text(
                      state.initial,
                      style: ts(16, weight: FontWeight.w700, color: AppColors.navy),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bonjour,', style: ts(13, color: AppColors.muted)),
                        const SizedBox(height: 2),
                        Text(
                          state.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: ts(17, weight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        SquareIconButton(icon: AppIcons.eye, label: state.hideAmounts ? 'Afficher les montants' : 'Masquer les montants', onTap: state.toggleHide),
        const SizedBox(width: 8),
        SquareIconButton(
          icon: AppIcons.bell,
          label: unread == 0 ? 'Alertes et notifications' : 'Alertes et notifications, $unread nouvelles',
          badge: unread > 0,
          onTap: () => Navigator.of(context).pushNamed(Routes.notifications),
        ),
      ],
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final small = ts(12, color: AppColors.heroMuted, tabular: true);
    if (!s.hasBudget) return _NoBudgetHero(state: s);
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Budget restant · ${monthNames[s.month - 1]}',
                  style: ts(13, weight: FontWeight.w500, color: AppColors.heroMuted),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(999)),
                child: Text(
                  'J-${s.daysLeft}',
                  style: ts(12, weight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Amount(s.mask((s.budgetLeft < 0 ? minus : '') + fmt(s.budgetLeft)), size: 40, unitSize: 20, color: s.budgetLeft < 0 ? const Color(0xFFFFB4A6) : Colors.white, letterSpacing: -1),
          ),
          const SizedBox(height: 6),
          Text.rich(
            TextSpan(
              style: ts(14, color: AppColors.heroMuted),
              children: [
                const TextSpan(text: 'soit environ '),
                TextSpan(
                  text: '${s.mask(fmt(s.perDay))} FCFA',
                  style: ts(14, weight: FontWeight.w700, color: Colors.white, tabular: true),
                ),
                const TextSpan(text: ' par jour'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ProgressTrack(value: s.consumption, color: s.consumption > 1 ? AppColors.over : AppColors.heroBar, height: 10, trackColor: Colors.white.withValues(alpha: 0.14)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text.rich(
                  TextSpan(
                    style: small,
                    children: [
                      TextSpan(
                        text: pct(s.consumption),
                        style: ts(12, weight: FontWeight.w700, color: Colors.white, tabular: true),
                      ),
                      TextSpan(text: ' consommé · ${s.mask(fmt(s.expense))} FCFA'),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text('Prévu ${s.mask(fmt(s.globalBudget))} FCFA', style: small),
            ],
          ),
        ],
      ),
    );
  }
}

/// Hero card of a month without a budget yet.
class _NoBudgetHero extends StatelessWidget {
  const _NoBudgetHero({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(28)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Budget · ${monthNames[state.month - 1]}',
            style: ts(13, weight: FontWeight.w500, color: AppColors.heroMuted),
          ),
          const SizedBox(height: 14),
          Text(
            'Aucun budget défini',
            style: ts(26, weight: FontWeight.w800, color: Colors.white, letterSpacing: -0.5),
          ),
          const SizedBox(height: 6),
          Text('Fixez votre budget du mois pour savoir chaque jour ce qu’il vous reste à dépenser.', style: ts(14, color: AppColors.heroMuted, height: 1.4)),
          const SizedBox(height: 18),
          PrimaryButton(label: 'Définir mon budget', icon: AppIcons.pencil, color: Colors.white, fg: AppColors.navy, onTap: () => Navigator.of(context).pushNamed(Routes.budgetEdit)),
        ],
      ),
    );
  }
}

class _FlowCard extends StatelessWidget {
  const _FlowCard({required this.label, required this.value, required this.icon, required this.bg, required this.fg, required this.type});

  /// Tab the add screen opens on when the card is tapped.
  final TxType type;
  final String label;
  final String value;
  final String icon;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    hint: type == TxType.income ? 'Ajouter un revenu' : 'Ajouter une dépense',
    child: AppCard(
      onTap: () => Navigator.of(context).pushNamed(Routes.ajout, arguments: type),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              IconTile(icon: icon, bg: bg, fg: fg, size: 28, radius: 9, iconSize: 16),
              const SizedBox(width: 8),
              Expanded(child: Text(label, style: ts(13, weight: FontWeight.w500, color: AppColors.muted))),
              AppIcon(AppIcons.plus, size: 16, color: fg, strokeWidth: 2.2),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Amount(value, size: 20, unitSize: 12, color: fg, weight: FontWeight.w700),
          ),
        ],
      ),
    ),
  );
}

class _LatestOperations extends StatelessWidget {
  const _LatestOperations({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final s = state;
    final today = dayOnly(s.now);
    final yesterday = today.subtract(const Duration(days: 1));
    final groups = <(String, List<Transaction>)>[
      ('Aujourd’hui', s.allTransactions.where((t) => dayOnly(t.date) == today).toList()),
      ('Hier', s.allTransactions.where((t) => dayOnly(t.date) == yesterday).toList()),
    ];
    return AppCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
            child: Row(
              children: [
                Expanded(
                  child: Text('Dernières opérations', style: ts(17, weight: FontWeight.w700)),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pushNamed(Routes.historique),
                  style: TextButton.styleFrom(foregroundColor: AppColors.teal, padding: EdgeInsets.zero, minimumSize: const Size(44, 36)),
                  child: Text(
                    'Tout voir',
                    style: ts(13, weight: FontWeight.w600, color: AppColors.teal),
                  ),
                ),
              ],
            ),
          ),
          for (final (label, list) in groups) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: ts(12, weight: FontWeight.w600, color: AppColors.muted),
                    ),
                  ),
                  Text(
                    s.mask(fcfaSigned(list.fold(0, (a, t) => a + t.signed))),
                    style: ts(12, weight: FontWeight.w600, color: AppColors.muted, tabular: true),
                  ),
                ],
              ),
            ),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 4, 10),
                child: Text('Aucune opération', style: ts(13, color: AppColors.muted)),
              ),
            for (final t in list) TransactionRow(t),
          ],
        ],
      ),
    );
  }
}

/// Operation row bound to the app state (category icon, subtitle, signed amount).
class TransactionRow extends StatelessWidget {
  const TransactionRow(this.t, {super.key, this.compact = false});
  final Transaction t;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final c = s.category(t.categoryId);
    final sub = t.hasTime ? '${c.name} · ${hhmm(t.date)}' : c.name;
    return TransactionTile(
      icon: IconTile.category(c, size: compact ? 40 : 44, radius: compact ? 12 : 14, iconSize: compact ? 18 : 20),
      title: t.label,
      subtitle: sub,
      amount: '${s.mask(fmtSigned(t.signed))} FCFA',
      amountColor: t.isExpense ? AppColors.ink : AppColors.positive,
      pending: compact && t.pendingSync,
      compact: compact,
    );
  }
}
