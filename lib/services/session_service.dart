import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists the signed-in NetID and theme preference across app restarts
/// until the user explicitly signs out or uninstalls the app.
class SessionService {
  SessionService._();

  static const String _netIdKey = 'logged_in_netid';
  static const String _themeModeKey = 'theme_mode';
  static const String _generatedQrsKey = 'generated_mess_qrs';
  static const String _verifiedQrsKey = 'verified_mess_qrs';

  static Future<String?> getLoggedInNetId() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_netIdKey);
    if (value == null || value.isEmpty) return null;
    return value;
  }

  static Future<void> saveLoggedInNetId(String netId) async {
    final prefs = await SharedPreferences.getInstance();
    final previous = prefs.getString(_netIdKey);
    if (previous != null && previous != netId) {
      await prefs.remove(_generatedQrsKey);
      await prefs.remove(_verifiedQrsKey);
    }
    await prefs.setString(_netIdKey, netId);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_netIdKey);
    await prefs.remove(_generatedQrsKey);
    await prefs.remove(_verifiedQrsKey);
  }

  /// Clears only the mess QR generation & verification cache for the current
  /// token counter session, keeping the signed-in NetID intact.
  static Future<void> clearMessQrSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_generatedQrsKey);
    await prefs.remove(_verifiedQrsKey);
  }

  static Future<bool> isMessQrGenerated(String tokenKey) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_generatedQrsKey) ?? const <String>[];
    return list.contains(tokenKey);
  }

  static Future<void> markMessQrGenerated(String tokenKey) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_generatedQrsKey) ?? <String>[];
    if (!list.contains(tokenKey)) {
      await prefs.setStringList(_generatedQrsKey, [...list, tokenKey]);
    }
  }

  static Future<bool> isMessQrVerified(String tokenKey) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_verifiedQrsKey) ?? const <String>[];
    return list.contains(tokenKey);
  }

  static Future<void> markMessQrVerified(String tokenKey) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_verifiedQrsKey) ?? <String>[];
    if (!list.contains(tokenKey)) {
      await prefs.setStringList(_verifiedQrsKey, [...list, tokenKey]);
    }
  }

  static Future<ThemeMode> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_themeModeKey);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static Future<void> saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }
}
