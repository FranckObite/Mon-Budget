import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'data/app_state.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent));
  runApp(MonBudgetApp(state: AppState()));
}

class MonBudgetApp extends StatelessWidget {
  const MonBudgetApp({super.key, required this.state, this.initialRoute = Routes.connexion});

  final AppState state;
  final String initialRoute;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: MaterialApp(
        title: 'Mon Budget',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        locale: const Locale('fr'),
        initialRoute: initialRoute,
        onGenerateRoute: Routes.onGenerate,
      ),
    );
  }
}
