import 'package:shared_preferences/shared_preferences.dart';

/// Persistent mock auth backed by SharedPreferences.
/// Works correctly in Firebase-deployed web builds where each page reload
/// resets Dart static state (in-memory maps do NOT survive reloads).
class MockAuth {
  static const _prefix = 'mock_auth_user_';

  /// Register a new user. Returns false if the email already exists.
  static Future<bool> register(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_prefix${email.toLowerCase()}';
    if (prefs.containsKey(key)) return false;
    await prefs.setString(key, password);
    return true;
  }

  /// Validate credentials. Returns true if email+password match.
  static Future<bool> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    final key = '$_prefix${email.toLowerCase()}';

    // Seed the built-in test account on first access.
    if (!prefs.containsKey('${_prefix}test@gmail.com')) {
      await prefs.setString('${_prefix}test@gmail.com', 'password123');
    }

    // Auto-registration fallback for developers:
    // If the account doesn't exist in local storage (e.g. after a clean build/wipe),
    // we auto-register it with the password provided so that you can log in
    // seamlessly without having to go through the signup screen again!
    if (!prefs.containsKey(key)) {
      if (email.contains('@') && password.isNotEmpty) {
        await prefs.setString(key, password);
        return true;
      }
    }

    final stored = prefs.getString(key);
    return stored != null && stored == password;
  }

  /// Check if an email is already registered.
  static Future<bool> isRegistered(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('$_prefix${email.toLowerCase()}');
  }

  /// Current user session management
  static Future<void> setCurrentUser(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mock_auth_current_user', email.toLowerCase());
  }

  static Future<String?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('mock_auth_current_user');
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('mock_auth_current_user');
  }

  static Future<void> setUserName(String email, String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mock_auth_user_${email.toLowerCase()}_name', name);
  }

  static Future<String> getUserName(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('mock_auth_user_${email.toLowerCase()}_name') ?? 'Test Student';
  }

  /// Onboarding status getters and setters
  static Future<void> setRegistrationCompleted(String email, bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('mock_auth_user_${email.toLowerCase()}_registrationCompleted', val);
  }

  static Future<bool> isRegistrationCompleted(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('mock_auth_user_${email.toLowerCase()}_registrationCompleted') ?? false;
  }

  static Future<void> setMobileVerified(String email, bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('mock_auth_user_${email.toLowerCase()}_mobileVerified', val);
  }

  static Future<bool> isMobileVerified(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('mock_auth_user_${email.toLowerCase()}_mobileVerified') ?? false;
  }

  static Future<void> setProfessionalProfileCompleted(String email, bool val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('mock_auth_user_${email.toLowerCase()}_professionalProfileCompleted', val);
  }

  static Future<bool> isProfessionalProfileCompleted(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('mock_auth_user_${email.toLowerCase()}_professionalProfileCompleted') ?? false;
  }

  static Future<void> setUserCurrentStep(String email, int step) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('mock_auth_user_${email.toLowerCase()}_currentStep', step);
  }

  static Future<int> getUserCurrentStep(String email) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('mock_auth_user_${email.toLowerCase()}_currentStep') ?? 0;
  }
}
