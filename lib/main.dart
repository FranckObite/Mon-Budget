import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app/router.dart';
import 'app/theme.dart';
import 'data/app_state.dart';
import 'data/auth_service.dart';
import 'data/language_prefs.dart';
import 'data/onboarding_prefs.dart';
import 'data/firestore_store.dart';
import 'firebase_options.dart';
import 'l10n/l10n.dart';
import 'widgets/system_bars.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Edge to edge on every Android version (it is forced from Android 15), so
  // the navigation bar always gets the strip painted by SystemBarsBackdrop.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(appSystemUiStyle);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true, cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED);

  final auth = AuthService();
  final state = AppState.live(auth: auth, language: await LanguagePrefs.load());
  final navigator = GlobalKey<NavigatorState>();

  void bind(User? user) {
    if (user == null) {
      final wasSignedIn = state.account != null;
      state.unbindAccount();
      if (wasSignedIn) navigator.currentState?.pushNamedAndRemoveUntil(Routes.connexion, (_) => false);
      return;
    }
    final name = (user.displayName?.trim().isNotEmpty ?? false) ? user.displayName!.trim() : (user.email ?? '').split('@').first;
    final account = Account(uid: user.uid, name: name, email: user.email);
    if (state.account?.uid == user.uid) {
      state.updateAccount(account);
    } else {
      state.bindAccount(account, FirestoreStore(uid: user.uid, name: name, email: user.email));
    }
  }

  bind(auth.currentUser);
  auth.userChanges.listen(bind);

  final String initialRoute;
  if (auth.currentUser != null) {
    initialRoute = Routes.home;
  } else {
    initialRoute = await OnboardingPrefs.seen() ? Routes.connexion : Routes.onboarding;
  }

  runApp(MonBudgetApp(state: state, navigatorKey: navigator, initialRoute: initialRoute));
}

class MonBudgetApp extends StatelessWidget {
  const MonBudgetApp({super.key, required this.state, this.initialRoute = Routes.connexion, this.navigatorKey});

  final AppState state;
  final String initialRoute;
  final GlobalKey<NavigatorState>? navigatorKey;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      // Rebuilt when the language changes (the rest of the state reaches the
      // screens through AppScope).
      child: ListenableBuilder(
        listenable: state,
        builder: (context, _) => MaterialApp(
          title: 'Mon Budget',
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          locale: state.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          initialRoute: initialRoute,
          onGenerateRoute: Routes.onGenerate,
          // Only the first screen: by default "/connexion" would also stack the
          // home screen ("/") underneath, reachable with the back button.
          onGenerateInitialRoutes: (name) => [Routes.onGenerate(RouteSettings(name: name))],
          builder: (context, child) => SystemBarsBackdrop(child: child ?? const SizedBox.shrink()),
        ),
      ),
    );
  }
}
