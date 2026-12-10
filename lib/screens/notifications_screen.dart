import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../l10n/l10n.dart';
import '../data/models.dart';
import '../widgets/common.dart';

/// 8 · Alertes — seuils 70/90/100 %, rappel quotidien, bilan mensuel (spec 3.6).
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  static (String, Color, Color) _style(AlertLevel l) => switch (l) {
    AlertLevel.over => (AppIcons.overCircle, const Color(0xFFFDE8E4), AppColors.negative),
    AlertLevel.warn90 => (AppIcons.warning, const Color(0xFFFFE9D6), AppColors.warn90Text),
    AlertLevel.warn70 => (AppIcons.warning, const Color(0xFFFFF1DC), AppColors.alertIcon),
    AlertLevel.reminder => (AppIcons.bell, AppColors.tealSoft, AppColors.teal),
    AlertLevel.report => (AppIcons.doc, const Color(0xFFE4EAF5), AppColors.navy),
    AlertLevel.info => (AppIcons.bell, AppColors.fill, AppColors.navy),
  };

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    final groups = <String, List<AppNotification>>{};
    for (final n in s.notifications) {
      (groups[n.group] ??= []).add(n);
    }
    const dots = {70: AppColors.warn70, 90: AppColors.warn90, 100: AppColors.over};

    return Scaffold(
      body: SafeArea(
        bottom: false,
        // Title bar and the « Rappel quotidien » card stay in place; only the
        // alerts scroll.
        child: FixedHeader(
          header: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    SquareIconButton(icon: AppIcons.chevronLeft, label: l.back, strokeWidth: 2, onTap: () => Navigator.of(context).maybePop()),
                    Expanded(
                      child: Text(
                        l.alertsTitle,
                        textAlign: TextAlign.center,
                        style: ts(17, weight: FontWeight.w700),
                      ),
                    ),
                    TextButton(
                      onPressed: s.unreadCount == 0 ? null : s.markNotificationsRead,
                      style: TextButton.styleFrom(minimumSize: const Size(44, 44), padding: const EdgeInsets.symmetric(horizontal: 4)),
                      child: Text(
                        l.markAllRead,
                        style: ts(13, weight: FontWeight.w700, color: s.unreadCount == 0 ? AppColors.chartIdle : AppColors.teal),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                AppCard(
                  radius: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const IconTile(icon: AppIcons.alarm, bg: AppColors.tealSoft, fg: AppColors.teal, size: 40, radius: 12),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(l.dailyReminder, style: ts(14, weight: FontWeight.w700)),
                                const SizedBox(height: 2),
                                Text(l.dailyReminderSub, style: ts(12, color: AppColors.muted)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          AppSwitch(value: s.dailyReminder, label: l.dailyReminder, onChanged: s.setDailyReminder),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Divider(height: 1, color: AppColors.hairline),
                      ),
                      Text(
                        l.alertWhenReaches,
                        style: ts(13, weight: FontWeight.w600, color: AppColors.slate),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final t in const [70, 90, 100]) ...[
                            PillChip(
                              label: percent(t),
                              height: 38,
                              selected: s.thresholds.contains(t),
                              leading: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(color: dots[t], shape: BoxShape.circle),
                              ),
                              onTap: () => s.toggleThreshold(t),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              if (groups.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Text(
                    l.noAlerts,
                    textAlign: TextAlign.center,
                    style: ts(14, color: AppColors.muted),
                  ),
                ),
              for (final g in groups.entries) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
                  child: Text(
                    g.key,
                    style: ts(12, weight: FontWeight.w600, color: AppColors.muted),
                  ),
                ),
                for (final n in g.value) ...[_NotificationCard(n: n, style: _style(n.level)), const SizedBox(height: 8)],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.n, required this.style});
  final AppNotification n;
  final (String, Color, Color) style;

  @override
  Widget build(BuildContext context) {
    final (icon, bg, fg) = style;
    return Semantics(
      label: n.unread ? context.l10n.unread : null,
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        onTap: () {
          final s = AppScope.read(context);
          if (n.target == Routes.bilan) {
            Navigator.of(context).pushNamed(Routes.bilan, arguments: s.lastClosedMonth);
          } else {
            openTarget(context, n.target);
          }
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconTile(icon: icon, bg: bg, fg: fg, size: 40, radius: 12),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(n.title, style: ts(14, weight: FontWeight.w700, height: 1.3)),
                          ),
                          const SizedBox(width: 8),
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(n.time, style: ts(11, color: AppColors.muted, tabular: true)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(n.body, style: ts(12, color: AppColors.slate, height: 1.4, tabular: true)),
                    ],
                  ),
                ),
              ],
            ),
            if (n.unread)
              Positioned(
                top: -4,
                left: -4,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.badge,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
