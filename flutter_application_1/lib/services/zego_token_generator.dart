import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// Zegocloud Token Generator
/// Generates authentication tokens for Zegocloud SDK
/// 
/// This is a CLIENT-SIDE implementation for development/testing.
/// In production, tokens should be generated from your secure backend server.
class ZegoTokenGenerator {
  /// Generate a token for Zegocloud authentication
  /// 
  /// [appID] - Your Zegocloud App ID
  /// [serverSecret] - Your Zegocloud Server Secret
  /// [userID] - The user ID for authentication
  /// [effectiveTimeInSeconds] - Token validity duration (default: 24 hours)
  static String generateToken({
    required int appID,
    required String serverSecret,
    required String userID,
    int effectiveTimeInSeconds = 86400, // 24 hours
  }) {
    try {
      // Generate random 16-byte nonce
      final random = Random.secure();
      final nonce = List<int>.generate(16, (_) => random.nextInt(256));
      final nonceStr = base64.encode(nonce);

      // Get current timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final expiry = timestamp + effectiveTimeInSeconds;

      // Create payload
      final payload = {
        'app_id': appID,
        'user_id': userID,
        'nonce': nonceStr,
        'ctime': timestamp,
        'expire': expiry,
      };

      // Convert payload to JSON string
      final jsonPayload = json.encode(payload);

      // Create signature
      final signatureInput = '$appID$userID$timestamp$expiry$nonceStr$serverSecret';
      final bytes = utf8.encode(signatureInput);
      final digest = md5.convert(bytes);
      final signature = digest.toString();

      // Encode payload to base64
      final payloadBase64 = base64.encode(utf8.encode(jsonPayload));

      // Combine signature and payload
      final token = '$signature.$payloadBase64';

      debugPrint('[ZegoToken] Generated token for user: $userID, expires: ${DateTime.fromMillisecondsSinceEpoch(expiry * 1000)}');
      return token;
    } catch (e) {
      debugPrint('[ZegoToken] Error generating token: $e');
      rethrow;
    }
  }

  /// Validate if a token is still valid
  static bool isTokenValid(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 2) return false;

      final payloadBase64 = parts[1];
      final payloadJson = utf8.decode(base64.decode(payloadBase64));
      final payload = json.decode(payloadJson);

      final expiry = payload['expire'] as int;
      final currentTime = DateTime.now().millisecondsSinceEpoch ~/ 1000;

      return currentTime < expiry;
    } catch (e) {
      debugPrint('[ZegoToken] Error validating token: $e');
      return false;
    }
  }
}
