import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Central place for environment values.
///
/// Load order (called once in [main]):
///   await Env.load();
class Env {
  Env._();

  static Future<void> load() async {
    await dotenv.load(fileName: 'assets/.env');
  }

  static String _require(String key) {
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      throw StateError(
        'Missing env var "$key".\n'
        'Edit assets/.env and fill in the required credentials.\n',
      );
    }
    return value;
  }

  static String _optional(String key, {String fallback = ''}) =>
      dotenv.env[key] ?? fallback;

  // Sarvam AI (voice consultation)
  static String get sarvamApiKey => _optional('SARVAM_API_KEY', fallback: '');

  // Zegocloud (video calling)
  static String get zegocloudAppId =>
      _optional('ZEGOCLOUD_APP_ID', fallback: '1234567890');
  static String get zegocloudAppSign =>
      _optional('ZEGOCLOUD_APP_SIGN', fallback: '');
  static String get zegocloudServerSecret =>
      _optional('ZEGOCLOUD_SERVER_SECRET', fallback: '');
  static String get zegocloudServerUrl => _optional(
    'ZEGOCLOUD_SERVER_URL',
    fallback: 'wss://webliveroom202638537-api.coolzcloud.com/ws',
  );
}
