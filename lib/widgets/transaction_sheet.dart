import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/router.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../l10n/l10n.dart';
import 'common.dart';

/// Details of an operation, with the option to delete it (after confirmation).
/// Deleting a deposit also takes it off its savings goal.
Future<void> showTransactionSheet(BuildContext context, Transaction t) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: AppColors.surface,
  showDragHandle: true,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  builder: (_) => _TransactionSheet(t),
);

/// Asks before deleting [t]; returns true once it is deleted.
Future<bool> confirmDeleteTransaction(BuildContext context, Transaction t) async {
  final s = AppScope.read(context);
  final l = context.l10n;
  final goal = s.goalOf(t);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(l.deleteTxTitle, style: ts(17, weight: FontWeight.w700)),
      content: Text([l.deleteTxBody(t.label, money(t.amount)), if (goal != null) l.deleteTxGoalBody(goal.name, money(t.amount))].join('\n\n'), style: ts(14, color: AppColors.slate, height: 1.45)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            l.cancel,
            style: ts(14, weight: FontWeight.w600, color: AppColors.slate),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            l.delete,
            style: ts(14, weight: FontWeight.w700, color: AppColors.negative),
          ),
        ),
      ],
    ),
  );
  if (ok != true) return false;
  s.deleteTransaction(t.id);
  return true;
}

class _TransactionSheet extends StatelessWidget {
  const _TransactionSheet(this.t);
  final Transaction t;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    final c = s.category(t.categoryId);
    final goal = s.goalOf(t);
    final when = '${dayHeading(t.date, s.now)}${t.hasTime ? ' · ${hhmm(t.date)}' : ''}';
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l.txDetails,
              style: ts(13, weight: FontWeight.w600, color: AppColors.muted),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconTile.category(c),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.label, style: ts(16, weight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text([c.name, ?s.subcategory(t.subcategoryId)?.name, when].join(' · '), style: ts(12, color: AppColors.muted)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  s.maskMoney(t.signed, signed: true),
                  style: ts(16, weight: FontWeight.w800, color: t.isExpense ? AppColors.ink : AppColors.positive, tabular: true),
                ),
              ],
            ),
            if (goal != null || t.note.isNotEmpty) const SizedBox(height: 12),
            if (goal != null) Text(l.txDepositTo(goal.name), style: ts(13, color: AppColors.slate)),
            if (t.note.isNotEmpty && t.note != t.label) Text(l.txNote(t.note), style: ts(13, color: AppColors.slate)),
            const SizedBox(height: 18),
            // Goal deposits are only deleted (then redone), so the goal stays right.
            if (goal == null) ...[
              PrimaryButton(
                label: l.editTx,
                icon: AppIcons.pencil,
                onTap: () {
                  final navigator = Navigator.of(context)..pop();
                  navigator.pushNamed(Routes.ajout, arguments: t);
                },
              ),
              const SizedBox(height: 10),
            ],
            OutlinedButton.icon(
              onPressed: () async {
                final navigator = Navigator.of(context);
                final messenger = ScaffoldMessenger.of(context);
                if (await confirmDeleteTransaction(context, t)) {
                  navigator.pop();
                  messenger.showSnackBar(SnackBar(content: Text(l.txDeletedSnack)));
                }
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.negative,
                minimumSize: const Size.fromHeight(48),
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: const AppIcon(AppIcons.close, size: 18, color: AppColors.negative, strokeWidth: 2),
              label: Text(
                l.deleteTx,
                style: ts(14, weight: FontWeight.w700, color: AppColors.negative),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
