import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// Generate ZegoCloud token for authentication
class ZegoTokenGenerator {
  /// Generate a token for ZegoCloud authentication
  ///
  /// [appId] - Your ZegoCloud App ID
  /// [serverSecret] - Your ZegoCloud Server Secret
  /// [userId] - The user ID
  /// [effectiveTimeInSeconds] - Token validity duration (default: 24 hours)
  static String generateToken({
    required int appId,
    required String serverSecret,
    required String userId,
    int effectiveTimeInSeconds = 86400, // 24 hours
  }) {
    // Token validity time (current time + effective duration)
    final int time = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final int nonce = Random().nextInt(2147483647);

    // Create payload
    final Map<String, dynamic> payload = {
      'app_id': appId,
      'user_id': userId,
      'nonce': nonce,
      'ctime': time,
      'expire': time + effectiveTimeInSeconds,
    };

    // Convert payload to JSON string
    final String payloadJson = jsonEncode(payload);

    // Generate signature using HMAC SHA256
    final key = utf8.encode(serverSecret);
    final bytes = utf8.encode(payloadJson);
    final hmacSha256 = Hmac(sha256, key);
    final digest = hmacSha256.convert(bytes);

    // Combine signature and payload
    final Map<String, dynamic> token = {
      'signature': digest.toString(),
      'payload': payloadJson,
    };

    // Encode to base64
    final String tokenString = jsonEncode(token);
    final String base64Token = base64Encode(utf8.encode(tokenString));

    // Add "04" prefix for version
    return '04$base64Token';
  }

  /// Generate a simple token (alternative method)
  static String generateSimpleToken({
    required int appId,
    required String serverSecret,
    required String userId,
  }) {
    try {
      return generateToken(
        appId: appId,
        serverSecret: serverSecret,
        userId: userId,
        effectiveTimeInSeconds: 86400, // 24 hours
      );
    } catch (e) {
      debugPrint('Error generating token: $e');
      rethrow;
    }
  }
}
