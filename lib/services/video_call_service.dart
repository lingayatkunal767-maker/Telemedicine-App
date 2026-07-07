import 'package:flutter/material.dart';
import 'package:flutter_application_1/screens/call/video_call_page.dart';

/// Mock Video Call Service
/// Handles video/voice consultations navigation without heavy SDKs
class VideoCallService {
  static Future<void> startCall({
    required BuildContext context,
    required String callID,
    String? calleeUserID,
    String? calleeUserName,
    bool isVideoCall = true,
    String? guestName,
  }) async {
    if (!context.mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => VideoCallPage(
          callID: callID,
          userName: calleeUserName ?? guestName ?? 'Patient',
          isVideoCall: isVideoCall,
        ),
      ),
    );
  }

  static Future<void> joinCall({
    required BuildContext context,
    required String callID,
    bool isVideoCall = true,
    String? guestName,
  }) async {
    startCall(
      context: context,
      callID: callID,
      guestName: guestName,
      isVideoCall: isVideoCall,
    );
  }

  static Future<void> startGroupCall({
    required BuildContext context,
    required String callID,
    bool isVideoCall = true,
    String? guestName,
  }) async {
    startCall(
      context: context,
      callID: callID,
      guestName: guestName,
      isVideoCall: isVideoCall,
    );
  }

  static String generateCallID(String appointmentId) {
    return 'call_$appointmentId';
  }
}
