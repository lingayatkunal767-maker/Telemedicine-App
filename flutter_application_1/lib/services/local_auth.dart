import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Local account store using SharedPreferences.
/// Used as a fallback when Firebase is not yet configured.
/// Stores accounts as { email -> { password, role, displayName } }.
class LocalAuth {
  static const _key = 'local_accounts';

  // ── Register ─────────────────────────────────────────────────
  /// Saves a new account. Returns `false` if email is already registered.
  static Future<bool> register({
    required String email,
    required String password,
    required String role,
    String displayName = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = _load(prefs);
    final normalised = email.toLowerCase().trim();
    if (accounts.containsKey(normalised)) return false;
    accounts[normalised] = {
      'password': password,
      'role': role,
      'displayName': displayName,
    };
    await prefs.setString(_key, jsonEncode(accounts));
    return true;
  }

  // ── Login ────────────────────────────────────────────────────
  /// Returns the registered role on success, or `null` on failure.
  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = _load(prefs);
    final normalised = email.toLowerCase().trim();
    final account = accounts[normalised];
    if (account == null) return null; // not registered
    if (account['password'] != password) return null; // wrong password
    return (account['role'] as String?) ?? 'Patient';
  }

  // ── Existence check ──────────────────────────────────────────
  static Future<bool> isRegistered(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final accounts = _load(prefs);
    return accounts.containsKey(email.toLowerCase().trim());
  }

  // ── Session (current logged-in user) ──────────────────────────
  static const _sessionKey = 'current_session_email';

  /// Saves the currently logged-in user's email to SharedPreferences.
  /// Call this right after a successful login.
  static Future<void> saveCurrentSession(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, email.toLowerCase().trim());
  }

  /// Returns the currently logged-in user's profile map, or null if none.
  /// Keys: 'email', 'name', 'role'
  static Future<Map<String, String>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_sessionKey);
    if (email == null || email.isEmpty) return null;
    final accounts = _load(prefs);
    final account = accounts[email];
    if (account == null) return {'email': email, 'name': '', 'role': 'Doctor'};
    return {
      'email': email,
      'name': (account['displayName'] as String?) ?? '',
      'role': (account['role'] as String?) ?? 'Doctor',
    };
  }

  /// Clears the current session (logout).
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  // ── Internal helper ──────────────────────────────────────────
  static Map<String, dynamic> _load(SharedPreferences prefs) {
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return {};
    }
  }
}
