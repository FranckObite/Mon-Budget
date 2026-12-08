import 'package:flutter/material.dart';

import '../app/currency.dart';
import '../app/format.dart';
import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/language_prefs.dart';
import '../l10n/l10n.dart';
import 'common.dart';

/// Name of a language in itself ("Français", "English").
String languageName(AppLocalizations l, String code) => code == 'fr' ? l.langFr : l.langEn;

/// Currency label for lists and the profile: "Euro (€ · EUR)".
String currencyLabel(Currency c) => '${c.name(AppFormat.lang)} (${c.symbol == c.code ? c.code : '${c.symbol} · ${c.code}'})';

/// Lets the user pick the account's currency. Amounts are kept as they are
/// (no conversion): when the account already has data, a dialog says so first.
Future<void> showCurrencySheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: AppColors.surface,
  showDragHandle: true,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  builder: (_) => SafeArea(top: false, child: _CurrencySheet()),
);

class _CurrencySheet extends StatefulWidget {
  const _CurrencySheet();

  @override
  State<_CurrencySheet> createState() => _CurrencySheetState();
}

class _CurrencySheetState extends State<_CurrencySheet> {
  String _query = '';

  Future<void> _pick(Currency c) async {
    final s = AppScope.read(context);
    final l = context.l10n;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (c == s.currency) return navigator.pop();
    final hasData = s.allTransactions.isNotEmpty || s.goals.isNotEmpty || s.hasBudget;
    if (hasData) {
      final sample = Money.pivot(12.5);
      final before = money(sample);
      final previous = AppFormat.currency;
      AppFormat.currency = c;
      final after = money(sample);
      AppFormat.currency = previous;
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(l.currencyConfirmTitle(c.name(AppFormat.lang)), style: ts(17, weight: FontWeight.w700)),
          content: Text(l.currencyConfirmBody(before, after), style: ts(14, color: AppColors.slate, height: 1.45)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l.cancel, style: ts(14, weight: FontWeight.w600, color: AppColors.slate)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l.change, style: ts(14, weight: FontWeight.w700, color: AppColors.teal)),
            ),
          ],
        ),
      );
      if (ok != true) return;
    }
    s.setCurrency(c);
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(l.currencyChangedSnack(c.name(AppFormat.lang)))));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    final q = _query.trim().toLowerCase();
    final list = [
      for (final c in Currencies.all)
        if (q.isEmpty || '${c.code} ${c.symbol} ${c.nameFr} ${c.nameEn}'.toLowerCase().contains(q)) c,
    ];
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(l.currencyTitle, style: ts(20, weight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(l.currencySub, style: ts(13, color: AppColors.muted, height: 1.4)),
                  const SizedBox(height: 12),
                  TextField(
                    style: ts(15),
                    onChanged: (v) => setState(() => _query = v),
                    decoration: fieldDecoration(l.currencySearch).copyWith(
                      prefixIcon: const Padding(padding: EdgeInsets.all(12), child: AppIcon(AppIcons.search, size: 18, color: AppColors.muted)),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(l.currencyNoResult, textAlign: TextAlign.center, style: ts(14, color: AppColors.muted)),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(8, 0, 8, 24),
                      itemCount: list.length,
                      itemBuilder: (context, i) {
                        final c = list[i];
                        final selected = c == s.currency;
                        return ListTile(
                          selected: selected,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          leading: Container(
                            width: 48,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: selected ? AppColors.tealSoft : AppColors.background, borderRadius: BorderRadius.circular(12)),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 4),
                                child: Text(c.symbol, style: ts(14, weight: FontWeight.w800, color: selected ? AppColors.teal : AppColors.navy)),
                              ),
                            ),
                          ),
                          title: Text(c.name(AppFormat.lang), style: ts(15, weight: FontWeight.w600)),
                          subtitle: Text(c.code, style: ts(12, color: AppColors.muted)),
                          trailing: selected ? const AppIcon(AppIcons.check, size: 18, color: AppColors.teal, strokeWidth: 2.2) : null,
                          onTap: () => _pick(c),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lets the user pick the interface language (kept on the device).
Future<void> showLanguageSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  backgroundColor: AppColors.surface,
  showDragHandle: true,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
  builder: (context) {
    final s = AppScope.of(context);
    final l = context.l10n;
    void pick(String? code) {
      s.setLanguage(code);
      LanguagePrefs.save(code);
      Navigator.of(context).pop();
    }

    Widget option(String? code, String title, {String? sub}) {
      final selected = code == null ? s.languageFromDevice : (!s.languageFromDevice && s.language == code);
      return ListTile(
        selected: selected,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        title: Text(title, style: ts(15, weight: FontWeight.w600)),
        subtitle: sub == null ? null : Text(sub, style: ts(12, color: AppColors.muted)),
        trailing: selected ? const AppIcon(AppIcons.check, size: 18, color: AppColors.teal, strokeWidth: 2.2) : null,
        onTap: () => pick(code),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: Text(l.languageTitle, style: ts(20, weight: FontWeight.w800)),
            ),
            option(null, l.languageDevice, sub: l.languageDeviceSub(languageName(l, AppState.deviceLanguage))),
            for (final code in appLanguages) option(code, languageName(l, code)),
          ],
        ),
      ),
    );
  },
);
