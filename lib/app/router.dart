import 'package:flutter/material.dart';

import '../data/models.dart';
import '../screens/accueil_screen.dart';
import '../screens/ajout_screen.dart';
import '../screens/bilan_screen.dart';
import '../screens/budget_edit_screen.dart';
import '../screens/budgets_screen.dart';
import '../screens/categories_screen.dart';
import '../screens/connexion_screen.dart';
import '../screens/epargne_screen.dart';
import '../screens/export_screen.dart';
import '../screens/historique_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/profil_screen.dart';
import '../screens/stats_screen.dart';
import '../widgets/bottom_nav.dart';

abstract final class Routes {
  static const onboarding = '/bienvenue';
  static const connexion = '/connexion';
  static const connexionEmail = '/connexion/email';
  static const home = '/';
  static const ajout = '/ajout';
  static const historique = '/historique';
  static const notifications = '/notifications';
  static const budgetEdit = '/budget-edit';
  static const bilan = '/bilan';
  static const export = '/export';
  static const profil = '/profil';
  static const categories = '/categories';

  // Tabs of the shell (opened by switching tab, not by pushing).
  static const budgets = '/budgets';
  static const epargne = '/epargne';
  static const stats = '/stats';

  static Route<dynamic> onGenerate(RouteSettings s) {
    final Widget page = switch (s.name) {
      onboarding => const OnboardingScreen(),
      connexion => const ConnexionScreen(),
      connexionEmail => EmailAuthScreen(signUp: s.arguments != false),
      ajout => switch (s.arguments) {
        final Transaction t => AjoutScreen(editing: t),
        final Category c => AjoutScreen(initialType: c.type, initialCategory: c.id),
        final TxType t => AjoutScreen(initialType: t),
        _ => const AjoutScreen(),
      },
      historique => HistoriqueScreen(filter: s.arguments is HistoryFilter ? s.arguments as HistoryFilter : null),
      notifications => const NotificationsScreen(),
      budgetEdit => const BudgetEditScreen(),
      bilan => BilanScreen(month: s.arguments as ArchivedMonth?),
      export => const ExportScreen(),
      profil => const ProfilScreen(),
      categories => const CategoriesScreen(),
      _ => const HomeShell(),
    };
    if (s.name == ajout) {
      return MaterialPageRoute(builder: (_) => page, settings: s, fullscreenDialog: true);
    }
    return MaterialPageRoute(builder: (_) => page, settings: s);
  }
}

/// Opens a route name coming from data (notification targets, links).
void openTarget(BuildContext context, String target) {
  const tabs = {Routes.home: 0, Routes.budgets: 1, Routes.epargne: 2, Routes.stats: 3};
  if (tabs.containsKey(target)) {
    HomeShell.tab.value = tabs[target]!;
    Navigator.of(context).popUntil((r) => r.settings.name == Routes.home || r.isFirst);
    return;
  }
  Navigator.of(context).pushNamed(target);
}

/// Main screen with the 4 tabs and the add button.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  /// Current tab, shared so that sub-screens can switch tabs.
  static final tab = ValueNotifier<int>(0);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(index: index, children: const [AccueilScreen(), BudgetsScreen(), EpargneScreen(), StatsScreen()]),
        bottomNavigationBar: BottomNav(index: index, onTab: (i) => tab.value = i, onAdd: () => Navigator.of(context).pushNamed(Routes.ajout)),
      ),
    );
  }
}
