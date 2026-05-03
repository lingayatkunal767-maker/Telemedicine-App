import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/env.dart';

/// Meeting Service - Manages video consultation meetings
class MeetingService {
  static String get baseUrl => Env.backendUrl;

  /// Create a new meeting
  static Future<Map<String, dynamic>> createMeeting({
    required String patientEmail,
    String? patientName,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/meetings'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'patientEmail': patientEmail,
          'patientName': patientName,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success']) {
        return data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to create meeting');
      }
    } catch (e) {
      print('[MeetingService] Error creating meeting: $e');
      rethrow;
    }
  }

  /// Get all active meetings (WAITING status)
  static Future<List<Map<String, dynamic>>> getActiveMeetings() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/meetings/active'),
        headers: {'Content-Type': 'application/json'},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return List<Map<String, dynamic>>.from(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch meetings');
      }
    } catch (e) {
      print('[MeetingService] Error fetching active meetings: $e');
      return []; // Return empty list on error
    }
  }

  /// Get all meetings with optional status filter
  static Future<List<Map<String, dynamic>>> getAllMeetings({
    String? status,
  }) async {
    try {
      final uri = status != null
          ? Uri.parse('$baseUrl/api/meetings?status=$status')
          : Uri.parse('$baseUrl/api/meetings');

      final response = await http.get(
        uri,
        headers: {'Content-Type': 'application/json'},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return List<Map<String, dynamic>>.from(data['data']);
      } else {
        throw Exception(data['message'] ?? 'Failed to fetch meetings');
      }
    } catch (e) {
      print('[MeetingService] Error fetching meetings: $e');
      return [];
    }
  }

  /// Get meeting by ID
  static Future<Map<String, dynamic>?> getMeetingById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/meetings/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return data['data'];
      } else {
        return null;
      }
    } catch (e) {
      print('[MeetingService] Error fetching meeting: $e');
      return null;
    }
  }

  /// Get meeting by meeting ID (call ID)
  static Future<Map<String, dynamic>?> getMeetingByMeetingId(
    String meetingId,
  ) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/meetings/call/$meetingId'),
        headers: {'Content-Type': 'application/json'},
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return data['data'];
      } else {
        return null;
      }
    } catch (e) {
      print('[MeetingService] Error fetching meeting by meeting ID: $e');
      return null;
    }
  }

  /// Update meeting status
  static Future<bool> updateMeetingStatus({
    required String id,
    required String status,
    String? doctorId,
    String? doctorName,
  }) async {
    try {
      final body = {'status': status};
      if (doctorId != null) body['doctorId'] = doctorId;
      if (doctorName != null) body['doctorName'] = doctorName;

      final response = await http.patch(
        Uri.parse('$baseUrl/api/meetings/$id'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      );

      final data = jsonDecode(response.body);
      return response.statusCode == 200 && data['success'];
    } catch (e) {
      print('[MeetingService] Error updating meeting: $e');
      return false;
    }
  }

  /// Doctor joins a meeting
  static Future<Map<String, dynamic>?> joinMeeting({
    required String id,
    required String doctorId,
    required String doctorName,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/meetings/$id/join'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'doctorId': doctorId, 'doctorName': doctorName}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success']) {
        return data['data'];
      } else {
        throw Exception(data['message'] ?? 'Failed to join meeting');
      }
    } catch (e) {
      print('[MeetingService] Error joining meeting: $e');
      return null;
    }
  }

  /// Delete a meeting
  static Future<bool> deleteMeeting(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/meetings/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      final data = jsonDecode(response.body);
      return response.statusCode == 200 && data['success'];
    } catch (e) {
      print('[MeetingService] Error deleting meeting: $e');
      return false;
    }
  }
}
