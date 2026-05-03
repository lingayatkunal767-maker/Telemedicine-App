import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'local_auth.dart';

/// Simple Authentication Service
/// Local-only storage (no backend).
class SimpleAuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  /// Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  /// Get stored token (local only)
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Get stored user data
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw != null && raw.isNotEmpty) {
      try {
        return Map<String, dynamic>.from(json.decode(raw) as Map);
      } catch (_) {}
    }

    final local = await LocalAuth.getCurrentUser();
    if (local == null) return null;
    return _buildUserData(
      email: local['email'] ?? '',
      fullName: local['name'] ?? '',
      role: (local['role'] ?? 'PATIENT').toString(),
    );
  }

  /// Get current user ID
  static Future<String?> getUserId() async {
    final user = await getUserData();
    return user?['id']?.toString();
  }

  /// Get current user role
  static Future<String?> getUserRole() async {
    final user = await getUserData();
    return user?['role']?.toString();
  }

  /// Register a new user (local only)
  static Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String fullName,
    required String mobile,
    required String role,
    String? gender,
    String? dateOfBirth,
    String language = 'ENGLISH',
    Map<String, dynamic>? doctorDetails,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedRole = role.trim().toUpperCase();

    final registered = await LocalAuth.register(
      email: normalizedEmail,
      password: password,
      role: normalizedRole,
      displayName: fullName.trim(),
    );

    if (!registered) {
      return {
        'success': false,
        'message': 'Account already exists. Please login.',
      };
    }

    await LocalAuth.saveCurrentSession(normalizedEmail);

    final user = _buildUserData(
      email: normalizedEmail,
      fullName: fullName.trim(),
      mobile: mobile.trim(),
      role: normalizedRole,
      gender: gender,
      dateOfBirth: dateOfBirth,
      language: language,
      doctorDetails: doctorDetails,
    );

    await _saveAuth(user);
    return {'success': true, 'user': user};
  }

  /// Login with email and password (local only)
  static Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final role = await LocalAuth.login(
      email: normalizedEmail,
      password: password,
    );

    if (role == null) {
      return {'success': false, 'message': 'Invalid email or password'};
    }

    await LocalAuth.saveCurrentSession(normalizedEmail);

    final existing = await getUserData();
    if (existing != null &&
        (existing['email']?.toString().toLowerCase() == normalizedEmail)) {
      await _saveAuth(existing);
      return {'success': true, 'user': existing};
    }

    final current = await LocalAuth.getCurrentUser();
    final user = _buildUserData(
      email: normalizedEmail,
      fullName: current?['name'] ?? '',
      role: role,
    );

    await _saveAuth(user);
    return {'success': true, 'user': user};
  }

  /// Get current user details (local only)
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    return await getUserData();
  }

  /// Logout user (clear local data)
  static Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await LocalAuth.clearSession();
  }

  static Map<String, dynamic> _buildUserData({
    required String email,
    required String fullName,
    required String role,
    String? mobile,
    String? gender,
    String? dateOfBirth,
    String? language,
    Map<String, dynamic>? doctorDetails,
  }) {
    final id = 'local_${email.toLowerCase().hashCode.abs()}';
    final user = <String, dynamic>{
      'id': id,
      'email': email,
      'fullName': fullName,
      'role': role.toUpperCase(),
    };
    if (mobile != null && mobile.isNotEmpty) user['mobile'] = mobile;
    if (gender != null && gender.isNotEmpty) user['gender'] = gender;
    if (dateOfBirth != null && dateOfBirth.isNotEmpty) {
      user['dateOfBirth'] = dateOfBirth;
    }
    if (language != null && language.isNotEmpty) user['language'] = language;
    if (doctorDetails != null) user['doctorDetails'] = doctorDetails;
    return user;
  }

  static Future<void> _saveAuth(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    final token = 'local_${DateTime.now().millisecondsSinceEpoch}';
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, json.encode(user));
  }
}
