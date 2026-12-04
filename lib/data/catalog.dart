import 'package:flutter/material.dart';

import '../app/icons.dart';
import 'models.dart';

/// Fixed reference data shared by every account: the spec's categories
/// (sections 3.2 / 3.3), month-end advice and the savings goal styles.
abstract final class Catalog {
  static const expenseCategories = <Category>[
    Category(id: 'alim', name: 'Alimentation', shortLabel: 'Alimentation', icon: AppIcons.cart, bg: Color(0xFFE3F1EE), fg: Color(0xFF1F7A8C), type: TxType.expense),
    Category(id: 'transport', name: 'Transport', shortLabel: 'Transport', icon: AppIcons.car, bg: Color(0xFFE4EAF5), fg: Color(0xFF1B3358), type: TxType.expense),
    Category(id: 'logement', name: 'Logement & factures', shortLabel: 'Logement', icon: AppIcons.house, bg: Color(0xFFE9EDF2), fg: Color(0xFF3B4A5E), type: TxType.expense, fixedCharge: true),
    Category(id: 'sante', name: 'Santé', shortLabel: 'Santé', icon: AppIcons.heart, bg: Color(0xFFFBE6EA), fg: Color(0xFFA3264A), type: TxType.expense),
    Category(id: 'comm', name: 'Communication & Internet', shortLabel: 'Communic.', icon: AppIcons.wifi, bg: Color(0xFFEEE7F7), fg: Color(0xFF5B3D8F), type: TxType.expense),
    Category(id: 'loisirs', name: 'Loisirs', shortLabel: 'Loisirs', icon: AppIcons.play, bg: Color(0xFFEAF0FA), fg: Color(0xFF2E4D80), type: TxType.expense),
    Category(id: 'epargne', name: 'Épargne', shortLabel: 'Épargne', icon: AppIcons.coins, bg: Color(0xFFFFF1DC), fg: Color(0xFF9A4A06), type: TxType.expense),
    Category(id: 'autre', name: 'Autres dépenses', shortLabel: 'Autres', icon: AppIcons.dots, bg: Color(0xFFF0F2F5), fg: Color(0xFF5B6B80), type: TxType.expense),
  ];

  static const incomeCategories = <Category>[
    Category(id: 'salaire', name: 'Salaires', shortLabel: 'Salaires', icon: AppIcons.briefcase, bg: Color(0xFFDDF2EC), fg: Color(0xFF0F7B5F), type: TxType.income),
    Category(id: 'commerce', name: 'Activités commerciales', shortLabel: 'Activités commerciales', icon: AppIcons.store, bg: Color(0xFFDDF2EC), fg: Color(0xFF0F7B5F), type: TxType.income),
    Category(id: 'presta', name: 'Prestations & services', shortLabel: 'Prestations', icon: AppIcons.wrench, bg: Color(0xFFDDF2EC), fg: Color(0xFF0F7B5F), type: TxType.income),
    Category(id: 'complem', name: 'Revenus complémentaires', shortLabel: 'Revenus complém.', icon: AppIcons.plusCircle, bg: Color(0xFFDDF2EC), fg: Color(0xFF0F7B5F), type: TxType.income),
    Category(id: 'autrerec', name: 'Autres recettes', shortLabel: 'Autres recettes', icon: AppIcons.download, bg: Color(0xFFDDF2EC), fg: Color(0xFF0F7B5F), type: TxType.income),
  ];

  /// Most personal categories an account can keep active.
  static const maxCustomCategories = 30;

  /// Icons offered for a personal category (key stored in Firestore → label, path).
  static const categoryIcons = <String, (String, String)>{
    'cart': ('Courses', AppIcons.cart),
    'car': ('Véhicule', AppIcons.car),
    'fuel': ('Carburant', AppIcons.fuel),
    'house': ('Maison', AppIcons.house),
    'users': ('Famille, tontine', AppIcons.users),
    'school': ('École', AppIcons.school),
    'heart': ('Santé', AppIcons.heart),
    'gift': ('Cadeau, fête', AppIcons.gift),
    'shirt': ('Vêtements', AppIcons.shirt),
    'wifi': ('Internet', AppIcons.wifi),
    'play': ('Loisirs', AppIcons.play),
    'laptop': ('Matériel', AppIcons.laptop),
    'briefcase': ('Travail', AppIcons.briefcase),
    'store': ('Commerce', AppIcons.store),
    'wrench': ('Réparations', AppIcons.wrench),
    'money': ('Argent', AppIcons.money),
    'coins': ('Épargne', AppIcons.coins),
    'shield': ('Assurance', AppIcons.shield),
  };

  /// Colours offered for a personal category (key → label, background, foreground).
  static const categoryColors = <String, (String, Color, Color)>{
    'teal': ('Turquoise', Color(0xFFE3F1EE), Color(0xFF1F7A8C)),
    'navy': ('Bleu nuit', Color(0xFFE4EAF5), Color(0xFF1B3358)),
    'blue': ('Bleu', Color(0xFFEAF0FA), Color(0xFF2E4D80)),
    'violet': ('Violet', Color(0xFFEEE7F7), Color(0xFF5B3D8F)),
    'rose': ('Rose', Color(0xFFFBE6EA), Color(0xFFA3264A)),
    'amber': ('Ambre', Color(0xFFFFF1DC), Color(0xFF9A4A06)),
    'green': ('Vert', Color(0xFFDDF2EC), Color(0xFF0F7B5F)),
    'slate': ('Gris', Color(0xFFE9EDF2), Color(0xFF3B4A5E)),
  };

  /// Builds a personal category from its stored fields (unknown keys fall back to defaults).
  static Category customCategory({required String id, required String name, required TxType type, required String icon, required String color, bool archived = false}) {
    final i = categoryIcons[icon] ?? categoryIcons['money']!;
    final c = categoryColors[color] ?? categoryColors['slate']!;
    return Category(
      id: id,
      name: name,
      shortLabel: name,
      icon: i.$2,
      bg: c.$2,
      fg: c.$3,
      type: type,
      custom: true,
      archived: archived,
      iconKey: categoryIcons.containsKey(icon) ? icon : 'money',
      colorKey: categoryColors.containsKey(color) ? color : 'slate',
    );
  }

  /// Advice shown in the month-end report for an over-spent category.
  static const tips = <String, String>{
    'loisirs': 'Limitez les sorties à 2 par semaine pour tenir Loisirs dans son budget.',
    'alim': 'Faites les courses en une fois au marché en début de semaine.',
    'transport': 'Regroupez vos trajets ou privilégiez les transports partagés.',
    'comm': 'Comparez les forfaits : un forfait mensuel revient moins cher que les recharges.',
    'sante': 'Prévoyez une petite réserve Santé pour les imprévus.',
    'autre': 'Classez ces dépenses dans une vraie catégorie pour mieux les suivre.',
  };

  /// Look of a savings goal, stored in Firestore by its key.
  static const goalStyles = <String, GoalStyle>{
    'secu': GoalStyle(AppIcons.shield, Color(0xFFE4EAF5), Color(0xFF1B3358), Color(0xFF1B3358)),
    'ecole': GoalStyle(AppIcons.school, Color(0xFFFFF1DC), Color(0xFF9A4A06), Color(0xFFE8A33D)),
    'pc': GoalStyle(AppIcons.laptop, Color(0xFFE3F1EE), Color(0xFF145A68), Color(0xFF2A9D8F)),
    'maison': GoalStyle(AppIcons.house, Color(0xFFE9EDF2), Color(0xFF3B4A5E), Color(0xFF5B6B80)),
    'auto': GoalStyle(AppIcons.car, Color(0xFFEAF0FA), Color(0xFF2E4D80), Color(0xFF2E4D80)),
    'sante': GoalStyle(AppIcons.heart, Color(0xFFFBE6EA), Color(0xFFA3264A), Color(0xFFD64532)),
  };

  static GoalStyle goalStyle(String key) => goalStyles[key] ?? goalStyles['secu']!;
}

class GoalStyle {
  const GoalStyle(this.icon, this.bg, this.fg, this.fill);
  final String icon;
  final Color bg;
  final Color fg;
  final Color fill;
}
