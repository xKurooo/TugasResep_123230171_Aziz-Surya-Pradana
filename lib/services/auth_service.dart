import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _keyPrefix = 'user_';
  static const String _sessionKey = 'session_logged_in';
  static const String _currentUserKey = 'session_current_user';

  /// Register a new user. Returns error message or null on success.
  static Future<String?> register(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$username';

    // Check if username already exists
    if (prefs.containsKey(key)) {
      return 'Username sudah terdaftar';
    }

    // Save user credentials
    await prefs.setString(key, password);
    return null;
  }

  /// Login with username and password. Returns error message or null on success.
  static Future<String?> login(String username, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_keyPrefix$username';

    // Check if user exists
    if (!prefs.containsKey(key)) {
      return 'Username tidak ditemukan';
    }

    // Validate password
    final storedPassword = prefs.getString(key);
    if (storedPassword != password) {
      return 'Password salah';
    }

    // Set session
    await prefs.setBool(_sessionKey, true);
    await prefs.setString(_currentUserKey, username);
    return null;
  }

  /// Logout - clear session data
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    await prefs.remove(_currentUserKey);
  }

  /// Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_sessionKey) ?? false;
  }

  /// Get current logged in username
  static Future<String> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey) ?? '';
  }
}
