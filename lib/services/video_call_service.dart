import 'package:flutter/material.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/config/env.dart';
import 'simple_auth_service.dart';

/// Video Call Service using Zegocloud
/// Handles video/voice consultations between patients and doctors
/// Supports both authenticated users and guest mode
class VideoCallService {
  // Zegocloud configuration from env
  static int get appID {
    final id = int.parse(Env.zegocloudAppId);
    debugPrint('[VideoCall] App ID: $id');
    return id;
  }

  static String get appSign => Env.zegocloudAppSign;

  // ═══════════════════════════════════════════════════════════════════════
  // HELPER METHODS
  // ═══════════════════════════════════════════════════════════════════════

  /// Get user info (supports both authenticated and guest users)
  static Future<Map<String, String>> _getUserInfo({String? guestName}) async {
    try {
      // Try to get authenticated user first
      final user = await SimpleAuthService.getUserData();

      if (user != null && user['id'] != null) {
        String userName = 'User';
        if (user['fullName'] != null &&
            user['fullName'].toString().trim().isNotEmpty) {
          userName = user['fullName'].toString().trim();
        } else if (user['email'] != null &&
            user['email'].toString().contains('@')) {
          userName = user['email'].toString().split('@')[0];
        }

        debugPrint('[VideoCall] Using authenticated user: $userName');
        return {'userID': user['id'].toString(), 'userName': userName};
      }
    } catch (e) {
      debugPrint('[VideoCall] No authenticated user found: $e');
    }

    // Guest mode - use provided name or get from storage
    String userName = guestName ?? 'Guest';
    if (userName.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      userName =
          prefs.getString('guest_user_name') ??
          'Guest${DateTime.now().millisecondsSinceEpoch % 1000}';
    }

    // Generate guest ID from name
    final userID = 'guest_${userName.hashCode.abs()}';

    debugPrint('[VideoCall] Using guest mode: $userName (ID: $userID)');
    return {'userID': userID, 'userName': userName};
  }

  // ═══════════════════════════════════════════════════════════════════════
  // START CALL (Doctor initiates call to patient)
  // ═══════════════════════════════════════════════════════════════════════

  /// Start a video/voice call
  ///
  /// [context] - BuildContext for navigation
  /// [callID] - Unique call ID (use appointmentId)
  /// [calleeUserID] - User ID of the person being called (optional)
  /// [calleeUserName] - Name of the person being called (optional)
  /// [isVideoCall] - true for video, false for voice only
  /// [guestName] - Name to use in guest mode (if not logged in)
  static Future<void> startCall({
    required BuildContext context,
    required String callID,
    String? calleeUserID,
    String? calleeUserName,
    bool isVideoCall = true,
    String? guestName,
  }) async {
    try {
      // Get user info (authenticated or guest)
      final userInfo = await _getUserInfo(guestName: guestName);
      final userID = userInfo['userID']!;
      final userName = userInfo['userName']!;

      debugPrint(
        '[VideoCall] Starting call - UserID: $userID, UserName: $userName, CallID: $callID',
      );

      if (!context.mounted) return;

      // Navigate to call page with AppSign-based authentication
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            // Create config
            final config = isVideoCall
                ? ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
                : ZegoUIKitPrebuiltCallConfig.oneOnOneVoiceCall();

            debugPrint(
              '[VideoCall] Using AppSign for authentication: ${appSign.substring(0, 8)}...',
            );

            return ZegoUIKitPrebuiltCall(
              appID: appID,
              appSign: appSign,
              userID: userID,
              userName: userName,
              callID: callID,
              config: config,
            );
          },
        ),
      );
    } catch (e) {
      debugPrint('[VideoCall] Error: $e');
      // Show error to user
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start video call: $e'),
            backgroundColor: const Color(0xFFE57373),
          ),
        );
      }
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // JOIN CALL (Patient joins doctor's call)
  // ═══════════════════════════════════════════════════════════════════════

  /// Join an existing call
  ///
  /// [context] - BuildContext for navigation
  /// [callID] - The call ID to join (received from notification/appointment)
  /// [isVideoCall] - true for video, false for voice only
  /// [guestName] - Name to use in guest mode (if not logged in)
  static Future<void> joinCall({
    required BuildContext context,
    required String callID,
    bool isVideoCall = true,
    String? guestName,
  }) async {
    try {
      // Get user info (authenticated or guest)
      final userInfo = await _getUserInfo(guestName: guestName);
      final userID = userInfo['userID']!;
      final userName = userInfo['userName']!;

      debugPrint(
        '[VideoCall] Joining call - UserID: $userID, UserName: $userName, CallID: $callID',
      );
      debugPrint(
        '[VideoCall] Using AppSign for authentication: ${appSign.substring(0, 8)}...',
      );

      if (!context.mounted) return;

      // Navigate to call page
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ZegoUIKitPrebuiltCall(
            appID: appID,
            appSign: appSign,
            userID: userID,
            userName: userName,
            callID: callID,
            config: isVideoCall
                ? ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
                : ZegoUIKitPrebuiltCallConfig.oneOnOneVoiceCall(),
          ),
        ),
      );
    } catch (e) {
      debugPrint('[VideoCall] Error: $e');
      // Show error to user
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to join video call: $e'),
            backgroundColor: const Color(0xFFE57373),
          ),
        );
      }
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // GROUP CALL (Multiple participants)
  // ═══════════════════════════════════════════════════════════════════════

  /// Start a group video call
  /// For consultations with multiple doctors/specialists
  static Future<void> startGroupCall({
    required BuildContext context,
    required String callID,
    bool isVideoCall = true,
    String? guestName,
  }) async {
    try {
      // Get user info (authenticated or guest)
      final userInfo = await _getUserInfo(guestName: guestName);
      final userID = userInfo['userID']!;
      final userName = userInfo['userName']!;

      debugPrint(
        '[VideoCall] Starting group call - UserID: $userID, UserName: $userName, CallID: $callID',
      );
      debugPrint(
        '[VideoCall] Using AppSign for authentication: ${appSign.substring(0, 8)}...',
      );

      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ZegoUIKitPrebuiltCall(
            appID: appID,
            appSign: appSign,
            userID: userID,
            userName: userName,
            callID: callID,
            config: isVideoCall
                ? ZegoUIKitPrebuiltCallConfig.groupVideoCall()
                : ZegoUIKitPrebuiltCallConfig.groupVoiceCall(),
          ),
        ),
      );
    } catch (e) {
      debugPrint('[VideoCall] Error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start group call: $e'),
            backgroundColor: const Color(0xFFE57373),
          ),
        );
      }
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // CUSTOM CALL CONFIG (with recording, etc.)
  // ═══════════════════════════════════════════════════════════════════════

  /// Start a call with custom configuration
  /// Allows recording, screen sharing, etc.
  static Future<void> startCustomCall({
    required BuildContext context,
    required String callID,
    required ZegoUIKitPrebuiltCallConfig config,
    String? guestName,
  }) async {
    try {
      // Get user info (authenticated or guest)
      final userInfo = await _getUserInfo(guestName: guestName);
      final userID = userInfo['userID']!;
      final userName = userInfo['userName']!;

      debugPrint(
        '[VideoCall] Starting custom call - UserID: $userID, UserName: $userName, CallID: $callID',
      );
      debugPrint(
        '[VideoCall] Using AppSign for authentication: ${appSign.substring(0, 8)}...',
      );

      if (!context.mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ZegoUIKitPrebuiltCall(
            appID: appID,
            appSign: appSign,
            userID: userID,
            userName: userName,
            callID: callID,
            config: config,
          ),
        ),
      );
    } catch (e) {
      debugPrint('[VideoCall] Error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start call: $e'),
            backgroundColor: const Color(0xFFE57373),
          ),
        );
      }
      rethrow;
    }
  }

  // ═══════════════════════════════════════════════════════════════════════
  // HELPER: Generate Call ID
  // ═══════════════════════════════════════════════════════════════════════

  /// Generate a unique call ID based on appointment
  static String generateCallID(String appointmentId) {
    return 'call_$appointmentId';
  }

  // ═══════════════════════════════════════════════════════════════════════
  // HELPER: Custom Call Config for Medical Consultation
  // ═══════════════════════════════════════════════════════════════════════

  /// Get a pre-configured setup for medical video consultations
  static ZegoUIKitPrebuiltCallConfig getMedicalConsultationConfig() {
    return ZegoUIKitPrebuiltCallConfig.oneOnOneVideoCall()
      ..turnOnCameraWhenJoining = true
      ..turnOnMicrophoneWhenJoining = true
      ..useSpeakerWhenJoining = true
      ..audioVideoViewConfig.showSoundWavesInAudioMode = true
      ..audioVideoViewConfig.useVideoViewAspectFill = true
      ..topMenuBarConfig.buttons = [
        ZegoMenuBarButtonName.switchCameraButton,
        ZegoMenuBarButtonName.switchAudioOutputButton,
      ]
      ..bottomMenuBarConfig.buttons = [
        ZegoMenuBarButtonName.toggleMicrophoneButton,
        ZegoMenuBarButtonName.toggleCameraButton,
        ZegoMenuBarButtonName.hangUpButton,
        ZegoMenuBarButtonName.switchAudioOutputButton,
      ];
  }
}
