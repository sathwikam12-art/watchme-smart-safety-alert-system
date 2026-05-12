import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Authentication service for managing OTP-based login.
/// Uses SharedPreferences for persistent login state.
class AuthService {
  static const String _isLoggedInKey = 'isLoggedIn';
  static const String _phoneKey = 'phoneNumber';
  static const String _demoOtp = '123456';

  SharedPreferences? _prefs;

  /// Ensures SharedPreferences is initialized before any operation.
  Future<void> _ensureInitialized() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  /// Initializes SharedPreferences explicitly.
  /// This method is safe to call multiple times.
  Future<void> initialize() async {
    await _ensureInitialized();
  }

  /// Returns true if the user is currently logged in.
  Future<bool> isLoggedIn() async {
    await _ensureInitialized();
    return _prefs?.getBool(_isLoggedInKey) ?? false;
  }

  /// Validates and logs in the user using a simulated OTP.
  /// Returns true when the OTP is correct and login data is saved.
  Future<bool> loginWithOTP(String phone, String otp) async {
    await _ensureInitialized();

    final trimmedPhone = phone.trim();
    final trimmedOtp = otp.trim();

    if (trimmedPhone.isEmpty || trimmedPhone.length < 10) {
      return false;
    }

    if (trimmedOtp != _demoOtp) {
      return false;
    }

    try {
      await _prefs?.setBool(_isLoggedInKey, true);
      await _prefs?.setString(_phoneKey, trimmedPhone);
      return true;
    } catch (e) {
      // Log the error and return false to keep the app stable.
      // In production, send this error to a crash reporting tool.
      debugPrint('AuthService.loginWithOTP error: $e');
      return false;
    }
  }

  /// Retrieves the stored phone number for the logged-in user.
  Future<String?> getPhoneNumber() async {
    await _ensureInitialized();
    return _prefs?.getString(_phoneKey);
  }

  /// Logs out the current user by clearing session data.
  Future<void> logout() async {
    await _ensureInitialized();
    await _prefs?.setBool(_isLoggedInKey, false);
    await _prefs?.remove(_phoneKey);
  }
}
