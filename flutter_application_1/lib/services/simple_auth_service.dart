import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/env.dart';

/// Simple Authentication Service
/// Uses backend API only - NO Firebase, NO Google Sign In, NO Supabase
/// Just email/password with JWT tokens stored locally
class SimpleAuthService {
  // Backend URL - dynamically detected from network or .env file
  static String get _baseUrl => '${Env.backendUrl}/api';

  // Storage keys
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  // ═══════════════════════════════════════════════════════════════════════
  // AUTH STATE
  // ═══════════════════════════════════════════════════════════════════════

  /// Check if user is logged in
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Get stored JWT token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  /// Get stored user data
  static Future<Map<String, dynamic>?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(_userKey);
    if (userJson == null) return null;
    return json.decode(userJson);
  }

  /// Get current user ID
  static Future<String?> getUserId() async {
    final user = await getUserData();
    return user?['id'];
  }

  /// Get current user role
  static Future<String?> getUserRole() async {
    final user = await getUserData();
    return user?['role'];
  }

  // ═══════════════════════════════════════════════════════════════════════
  // SIGN UP (Registration)
  // ═══════════════════════════════════════════════════════════════════════

  /// Register a new user (Patient/Doctor/Pharmacist)
  static Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String fullName,
    required String mobile,
    required String role, // 'PATIENT', 'DOCTOR', 'PHARMACIST'
    String? gender,
    String? dateOfBirth,
    String language = 'ENGLISH',
    // For doctors only
    Map<String, dynamic>? doctorDetails,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/auth/register'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({
              'email': email,
              'password': password,
              'fullName': fullName,
              'mobile': mobile,
              'role': role,
              'gender': gender,
              'dateOfBirth': dateOfBirth,
              'language': language,
              if (doctorDetails != null) 'doctorDetails': doctorDetails,
            }),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception(
                'Connection timeout - Please check your internet and try again',
              );
            },
          );

      final data = json.decode(response.body);

      if (response.statusCode == 201) {
        // Save token and user data
        await _saveAuth(data['token'], data['user']);
        return {'success': true, 'user': data['user']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Registration failed',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // SIGN IN (Login)
  // ═══════════════════════════════════════════════════════════════════════

  /// Login with email and password
  static Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/auth/login'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode({'email': email, 'password': password}),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception(
                'Connection timeout - Please check your internet and try again',
              );
            },
          );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        // Save token and user data
        await _saveAuth(data['token'], data['user']);
        return {'success': true, 'user': data['user']};
      } else {
        return {'success': false, 'message': data['message'] ?? 'Login failed'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // GET CURRENT USER
  // ═══════════════════════════════════════════════════════════════════════

  /// Fetch current user details from backend
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    try {
      final token = await getToken();
      if (token == null) return null;

      final response = await http.get(
        Uri.parse('$_baseUrl/auth/me'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Update stored user data
        await _saveUserData(data['user']);
        return data['user'];
      }
      return null;
    } catch (e) {
      print('Error fetching user: $e');
      return null;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // UPDATE PROFILE
  // ═══════════════════════════════════════════════════════════════════════

  /// Update user profile
  static Future<Map<String, dynamic>> updateProfile({
    String? fullName,
    String? mobile,
    String? gender,
    String? dateOfBirth,
    String? language,
    String? profilePhoto,
  }) async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.put(
        Uri.parse('$_baseUrl/auth/update-profile'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          if (fullName != null) 'fullName': fullName,
          if (mobile != null) 'mobile': mobile,
          if (gender != null) 'gender': gender,
          if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
          if (language != null) 'language': language,
          if (profilePhoto != null) 'profilePhoto': profilePhoto,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        await _saveUserData(data['user']);
        return {'success': true, 'user': data['user']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Update failed',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // CHANGE PASSWORD
  // ═══════════════════════════════════════════════════════════════════════

  /// Change password
  static Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'success': false, 'message': 'Not authenticated'};
      }

      final response = await http.put(
        Uri.parse('$_baseUrl/auth/change-password'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'currentPassword': currentPassword,
          'newPassword': newPassword,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': data['message']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Password change failed',
        };
      }
    } catch (e) {
      return {'success': false, 'message': 'Network error: $e'};
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // SIGN OUT
  // ═══════════════════════════════════════════════════════════════════════

  /// Logout user (clear local data)
  static Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  // ═══════════════════════════════════════════════════════════════════════
  // PRIVATE HELPERS
  // ═══════════════════════════════════════════════════════════════════════

  /// Save auth token and user data
  static Future<void> _saveAuth(String token, Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, json.encode(user));
  }

  /// Save user data only
  static Future<void> _saveUserData(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, json.encode(user));
  }

  // ═══════════════════════════════════════════════════════════════════════
  // AUTHENTICATED HTTP REQUESTS
  // ═══════════════════════════════════════════════════════════════════════

  /// Make authenticated GET request
  static Future<http.Response> authenticatedGet(String endpoint) async {
    final token = await getToken();
    return http.get(
      Uri.parse('$_baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }

  /// Make authenticated POST request
  static Future<http.Response> authenticatedPost(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();
    return http.post(
      Uri.parse('$_baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(body),
    );
  }

  /// Make authenticated PUT request
  static Future<http.Response> authenticatedPut(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final token = await getToken();
    return http.put(
      Uri.parse('$_baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode(body),
    );
  }

  /// Make authenticated DELETE request
  static Future<http.Response> authenticatedDelete(String endpoint) async {
    final token = await getToken();
    return http.delete(
      Uri.parse('$_baseUrl$endpoint'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }
}
