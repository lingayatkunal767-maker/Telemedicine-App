import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/env.dart';

/// Central API service for the backend
/// Backend URL is automatically detected using network scanning
class ApiService {
  // ═══════════════════════════════════════════════════════════════════════════
  // CONFIGURATION
  // ═══════════════════════════════════════════════════════════════════════════

  // Backend URL - dynamically detected from network or .env file
  static String get baseUrl => '${Env.backendUrl}/api';

  static String? _authToken;

  // ═══════════════════════════════════════════════════════════════════════════
  // HEADERS
  // ═══════════════════════════════════════════════════════════════════════════

  static Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_authToken != null) 'Authorization': 'Bearer $_authToken',
  };

  // ═══════════════════════════════════════════════════════════════════════════
  // TOKEN MANAGEMENT
  // ═══════════════════════════════════════════════════════════════════════════

  /// Set authentication token
  static void setToken(String token) {
    _authToken = token;
    _saveToken(token);
  }

  /// Clear authentication token
  static Future<void> clearToken() async {
    _authToken = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  /// Load token from storage
  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
  }

  /// Save token to storage
  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // HTTP METHODS
  // ═══════════════════════════════════════════════════════════════════════════

  /// GET request
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/$endpoint'), headers: _headers)
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// POST request
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/$endpoint'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// PUT request
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/$endpoint'),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// DELETE request
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await http
          .delete(Uri.parse('$baseUrl/$endpoint'), headers: _headers)
          .timeout(const Duration(seconds: 30));

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // RESPONSE HANDLING
  // ═══════════════════════════════════════════════════════════════════════════

  static Map<String, dynamic> _handleResponse(http.Response response) {
    final body = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else {
      throw ApiException(
        message: body['message'] ?? 'Something went wrong',
        statusCode: response.statusCode,
        error: body['error'],
      );
    }
  }

  static Exception _handleError(dynamic error) {
    if (error is ApiException) return error;

    if (error.toString().contains('SocketException') ||
        error.toString().contains('NetworkException')) {
      return ApiException(
        message: 'No internet connection. Please check your network.',
        statusCode: 0,
      );
    }

    if (error.toString().contains('TimeoutException')) {
      return ApiException(
        message: 'Request timeout. Please try again.',
        statusCode: 408,
      );
    }

    return ApiException(
      message: 'Something went wrong: ${error.toString()}',
      statusCode: 500,
    );
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // AUTHENTICATION APIs
  // ═══════════════════════════════════════════════════════════════════════════

  /// Register new user
  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String fullName,
    required String mobile,
    required String role,
    String? gender,
    String? dateOfBirth,
    String? language,
    Map<String, dynamic>? doctorDetails,
  }) async {
    final result = await post('auth/register', {
      'email': email,
      'password': password,
      'fullName': fullName,
      'mobile': mobile,
      'role': role,
      if (gender != null) 'gender': gender,
      if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
      if (language != null) 'language': language,
      if (doctorDetails != null) 'doctorDetails': doctorDetails,
    });

    // Save token
    if (result['token'] != null) {
      setToken(result['token']);
    }

    return result;
  }

  /// Login user
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final result = await post('auth/login', {
      'email': email,
      'password': password,
    });

    // Save token
    if (result['token'] != null) {
      setToken(result['token']);
    }

    return result;
  }

  /// Get current user
  static Future<Map<String, dynamic>> getMe() async {
    return await get('auth/me');
  }

  /// Update profile
  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> data,
  ) async {
    return await put('auth/update-profile', data);
  }

  /// Logout
  static Future<void> logout() async {
    await clearToken();
    await post('auth/logout', {});
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // DOCTOR APIs
  // ═══════════════════════════════════════════════════════════════════════════

  /// Get all doctors
  static Future<Map<String, dynamic>> getDoctors({
    String? specialization,
    String? city,
    int page = 1,
    int limit = 10,
  }) async {
    String queryString = 'doctors?page=$page&limit=$limit';
    if (specialization != null)
      queryString += '&specialization=$specialization';
    if (city != null) queryString += '&city=$city';

    return await get(queryString);
  }

  /// Search doctors
  static Future<Map<String, dynamic>> searchDoctors(String query) async {
    return await get('doctors/search?q=$query');
  }

  /// Get doctor by ID
  static Future<Map<String, dynamic>> getDoctorById(String id) async {
    return await get('doctors/$id');
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // APPOINTMENT APIs
  // ═══════════════════════════════════════════════════════════════════════════

  /// Book appointment
  static Future<Map<String, dynamic>> bookAppointment({
    required String doctorId,
    required String appointmentDate,
    required Map<String, String> timeSlot,
    required String patientName,
    required String patientAge,
    required String patientGender,
    required String chiefComplaint,
    List<String>? symptoms,
    String? consultationType,
  }) async {
    return await post('appointments', {
      'doctorId': doctorId,
      'appointmentDate': appointmentDate,
      'timeSlot': timeSlot,
      'patientName': patientName,
      'patientAge': patientAge,
      'patientGender': patientGender,
      'chiefComplaint': chiefComplaint,
      if (symptoms != null) 'symptoms': symptoms,
      if (consultationType != null) 'consultationType': consultationType,
    });
  }

  /// Get my appointments
  static Future<Map<String, dynamic>> getMyAppointments({
    String? status,
    String? startDate,
    String? endDate,
  }) async {
    String queryString = 'appointments/my?';
    if (status != null) queryString += 'status=$status&';
    if (startDate != null) queryString += 'startDate=$startDate&';
    if (endDate != null) queryString += 'endDate=$endDate&';

    return await get(queryString);
  }

  /// Cancel appointment
  static Future<Map<String, dynamic>> cancelAppointment(
    String id,
    String reason,
  ) async {
    return await put('appointments/$id/cancel', {'reason': reason});
  }

  // ═══════════════════════════════════════════════════════════════════════════
  // MEDICINE APIs
  // ═══════════════════════════════════════════════════════════════════════════

  /// Get all medicines
  static Future<Map<String, dynamic>> getMedicines({
    String? category,
    int page = 1,
    int limit = 20,
  }) async {
    String queryString = 'medicines?page=$page&limit=$limit';
    if (category != null) queryString += '&category=$category';

    return await get(queryString);
  }

  /// Search medicines
  static Future<Map<String, dynamic>> searchMedicines(String query) async {
    return await get('medicines/search?q=$query');
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// CUSTOM EXCEPTION
// ═══════════════════════════════════════════════════════════════════════════

class ApiException implements Exception {
  final String message;
  final int statusCode;
  final String? error;

  ApiException({required this.message, required this.statusCode, this.error});

  @override
  String toString() => message;
}
