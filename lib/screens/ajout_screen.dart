import 'package:flutter/material.dart';

import '../app/format.dart';
import '../app/icons.dart';
import '../app/theme.dart';
import '../data/app_state.dart';
import '../data/models.dart';
import '../widgets/category_sheet.dart';
import '../widgets/common.dart';

/// 2 · Nouvelle opération — saisie rapide, fonctionne hors connexion.
class AjoutScreen extends StatefulWidget {
  const AjoutScreen({super.key, this.initialType = TxType.expense});

  /// Tab shown on opening: the home cards open it on Revenu or Dépense.
  final TxType initialType;

  @override
  State<AjoutScreen> createState() => _AjoutScreenState();
}

enum _DateChoice { today, yesterday, other }

class _AjoutScreenState extends State<AjoutScreen> {
  late TxType _type = widget.initialType;
  String _amount = '';
  late String _cat = _type == TxType.expense ? 'alim' : 'salaire';
  _DateChoice _date = _DateChoice.today;
  DateTime? _otherDate;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _isExpense => _type == TxType.expense;
  int get _value => int.tryParse(_amount) ?? 0;

  void _press(String k) {
    setState(() {
      var a = _amount;
      if (k == 'back') {
        a = a.isEmpty ? a : a.substring(0, a.length - 1);
      } else if (k == '000') {
        if (a.isNotEmpty) a += '000';
      } else if (!(a.isEmpty && k == '0')) {
        a += k;
      }
      if (a.length <= 9) _amount = a;
    });
  }

  void _setType(TxType t) => setState(() {
    _type = t;
    _cat = t == TxType.expense ? 'alim' : 'salaire';
  });

  Future<void> _pickDate(AppState s) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _otherDate ?? s.now,
      firstDate: DateTime(s.year - 1, 1, 1),
      lastDate: s.now,
      helpText: 'Date de l’opération',
      cancelText: 'Annuler',
      confirmText: 'Valider',
    );
    if (picked != null) {
      setState(() {
        _otherDate = picked;
        _date = _DateChoice.other;
      });
    }
  }

  void _save(AppState s) {
    final today = dayOnly(s.now);
    final (date, hasTime) = switch (_date) {
      _DateChoice.today => (s.now, true),
      _DateChoice.yesterday => (today.subtract(const Duration(days: 1)).add(const Duration(hours: 12)), false),
      _DateChoice.other => (_otherDate!.add(const Duration(hours: 12)), false),
    };
    s.addTransaction(type: _type, categoryId: _cat, amount: _value, date: date, hasTime: hasTime, note: _note.text);
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(SnackBar(content: Text('${_isExpense ? 'Dépense' : 'Revenu'} de ${fcfa(_value)} enregistré${_isExpense ? 'e' : ''}')));
  }

  (String, Color, Color) _hint(AppState s) {
    const teal = (Color(0xFFE3F1EE), Color(0xFF145A68));
    const amber = (Color(0xFFFFF1DC), Color(0xFF7A3E05));
    const red = (Color(0xFFFDE8E4), Color(0xFF9B1C14));
    if (!_isExpense) return ('Ajouté au solde disponible du mois', AppColors.positiveBg, const Color(0xFF0B5E49));
    final b = s.budgets.firstWhere((b) => b.category.id == _cat);
    final after = b.spent + _value;
    final left = b.cap - after;
    if (b.cap > 0 && b.spent >= b.cap) {
      final txt = b.spent > b.cap ? 'Budget déjà dépassé de ${fcfa(b.spent - b.cap)}' : 'Budget de la catégorie déjà atteint';
      return (txt, red.$1, red.$2);
    }
    if (after > b.cap) return ('Dépassera le budget de ${fcfa(after - b.cap)}', red.$1, red.$2);
    final ratio = b.cap == 0 ? 0 : after / b.cap;
    if (ratio >= 0.9) return ('Alerte 90 % · reste ensuite ${fcfa(left)}', amber.$1, amber.$2);
    if (ratio >= 0.7) return ('Alerte 70 % · reste ensuite ${fcfa(left)}', amber.$1, amber.$2);
    return ('Reste ensuite ${fcfa(left)} en ${b.category.name}', teal.$1, teal.$2);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cats = _isExpense ? s.expenseCategories : s.incomeCategories;
    final accent = _isExpense ? AppColors.navy : AppColors.positive;
    final (hint, hintBg, hintFg) = _hint(s);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: box.maxHeight - 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BackHeader(title: 'Nouvelle opération', closeIcon: true, backBg: AppColors.background),
                    const SizedBox(height: 14),
                    Segmented<TxType>(items: const [(TxType.expense, 'Dépense'), (TxType.income, 'Revenu')], value: _type, selectedColor: accent, onChanged: _setType),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 78,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Semantics(
                              liveRegion: true,
                              child: Amount('${_isExpense ? minus : '+'}${fmt(_value)}', size: 40, unitSize: 20, color: _isExpense ? AppColors.ink : AppColors.positive, letterSpacing: -1.2),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: hintBg, borderRadius: BorderRadius.circular(999)),
                            child: Text(
                              hint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ts(12, weight: FontWeight.w600, color: hintFg, tabular: true),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GridView.count(
                      crossAxisCount: _isExpense ? 4 : 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: _isExpense ? 80 / 62 : 109 / 62,
                      children: [
                        for (final c in cats) _CategoryButton(category: c, selected: c.id == _cat, accent: accent, onTap: () => setState(() => _cat = c.id)),
                        _NewCategoryButton(
                          onTap: () async {
                            final c = await showNewCategorySheet(context, type: _type, lockType: true);
                            if (c != null && mounted) setState(() => _cat = c.id);
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        PillChip(label: 'Aujourd’hui', selected: _date == _DateChoice.today, radius: 12, activeColor: accent, onTap: () => setState(() => _date = _DateChoice.today)),
                        const SizedBox(width: 8),
                        PillChip(label: 'Hier', selected: _date == _DateChoice.yesterday, radius: 12, activeColor: accent, onTap: () => setState(() => _date = _DateChoice.yesterday)),
                        const SizedBox(width: 8),
                        if (_date == _DateChoice.other && _otherDate != null)
                          PillChip(label: '${_otherDate!.day} ${monthAbbr[_otherDate!.month - 1]}', selected: true, radius: 12, activeColor: accent, onTap: () => _pickDate(s))
                        else
                          Semantics(
                            button: true,
                            label: 'Choisir une autre date',
                            child: Material(
                              color: AppColors.surface,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: const BorderSide(color: AppColors.border),
                              ),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () => _pickDate(s),
                                child: const SizedBox(width: 44, height: 40, child: Center(child: AppIcon(AppIcons.calendar, size: 18))),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          const AppIcon(AppIcons.pencil, size: 18, color: AppColors.muted),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _note,
                              style: ts(14),
                              textInputAction: TextInputAction.done,
                              decoration: InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                hintText: 'Ajouter une note (facultatif)',
                                hintStyle: ts(14, color: const Color(0xFF7A8799)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      childAspectRatio: 112 / 48,
                      children: [
                        for (final k in const ['1', '2', '3', '4', '5', '6', '7', '8', '9', '000', '0', 'back'])
                          Semantics(
                            button: true,
                            label: k == 'back' ? 'Effacer' : (k == '000' ? 'Trois zéros' : k),
                            excludeSemantics: true,
                            child: Material(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(14),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(14),
                                onTap: () => _press(k),
                                onLongPress: k == 'back' ? () => setState(() => _amount = '') : null,
                                child: Center(
                                  child: k == 'back' ? const AppIcon(AppIcons.backspace, size: 24, color: AppColors.ink) : Text(k, style: ts(22, weight: FontWeight.w600, tabular: true)),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    PrimaryButton(label: _isExpense ? 'Enregistrer la dépense' : 'Enregistrer le revenu', icon: AppIcons.check, onTap: _value > 0 ? () => _save(s) : null),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const AppIcon(AppIcons.cloudCheck, size: 14, color: AppColors.muted),
                        const SizedBox(width: 6),
                        Text('Enregistrée même hors connexion, synchronisée ensuite', style: ts(11, color: AppColors.muted)),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NewCategoryButton extends StatelessWidget {
  const _NewCategoryButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Créer une nouvelle catégorie',
      excludeSemantics: true,
      child: Material(
        color: AppColors.background,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppIcon(AppIcons.plus, size: 20, color: AppColors.teal, strokeWidth: 2.2),
              const SizedBox(height: 4),
              Text('Nouvelle', style: ts(11, weight: FontWeight.w700, color: AppColors.teal)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({required this.category, required this.selected, required this.accent, required this.onTap});
  final Category category;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : AppColors.slate;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? accent : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: selected ? accent : AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIcon(category.icon, size: 20, color: fg),
                const SizedBox(height: 4),
                Text(
                  category.shortLabel,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ts(11, weight: FontWeight.w600, color: fg, height: 1.15),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
