import 'package:shared_preferences/shared_preferences.dart';

/// Language chosen in the profile, kept on the device (it applies before
/// sign-in too). Null: follow the device language.
abstract final class LanguagePrefs {
  static const _key = 'language';

  static Future<String?> load() async {
    try {
      return (await SharedPreferences.getInstance()).getString(_key);
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(String? code) async {
    try {
      final p = await SharedPreferences.getInstance();
      code == null ? await p.remove(_key) : await p.setString(_key, code);
    } catch (_) {
      // Not critical: the device language would be used next time.
    }
  }
}
