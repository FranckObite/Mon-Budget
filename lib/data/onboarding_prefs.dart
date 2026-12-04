import 'package:shared_preferences/shared_preferences.dart';

/// Remembers on the device that the onboarding was shown (first launch only).
abstract final class OnboardingPrefs {
  static const _key = 'onboardingSeen';

  static Future<bool> seen() async {
    try {
      return (await SharedPreferences.getInstance()).getBool(_key) ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> markSeen() async {
    try {
      await (await SharedPreferences.getInstance()).setBool(_key, true);
    } catch (_) {
      // Not critical: the onboarding would simply show again next time.
    }
  }
}
