import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../services/network_service.dart';

/// Central place for all environment / secret values.
///
/// Load order (called once in [main]):
///   await Env.load();
///
/// Usage anywhere:
///   Env.sarvamApiKey
///   Env.zegocloudAppId
class Env {
  Env._(); // non-instantiable

  // Cache for dynamically detected backend URL
  static String? _cachedBackendUrl;

  // ─── Loader ─────────────────────────────────────────────────────────────────
  static Future<void> load() async {
    await dotenv.load(fileName: 'assets/.env');

    // Detect backend URL after loading .env
    await _detectBackendUrl();
  }

  /// Detect backend URL dynamically by scanning the network
  static Future<void> _detectBackendUrl() async {
    try {
      print('');
      print(
        '╔════════════════════════════════════════════════════════════════╗',
      );
      print(
        '║  🔍 DETECTING BACKEND SERVER                                   ║',
      );
      print(
        '╚════════════════════════════════════════════════════════════════╝',
      );

      // Get static IP from .env as fallback
      final staticUrl = _optional('BACKEND_API_URL', fallback: '');
      print(
        '[Env] Static IP from .env: ${staticUrl.isNotEmpty ? staticUrl : 'Not set'}',
      );

      // Detect the backend URL (tests static first, then scans network)
      _cachedBackendUrl = await NetworkService.getBackendUrl(
        staticIP: staticUrl,
        port: 5000,
      );

      // Remove /api suffix if present
      if (_cachedBackendUrl!.endsWith('/api')) {
        _cachedBackendUrl = _cachedBackendUrl!.substring(
          0,
          _cachedBackendUrl!.length - 4,
        );
      }

      print('');
      print(
        '╔════════════════════════════════════════════════════════════════╗',
      );
      print(
        '║  ✅ BACKEND CONFIGURED                                         ║',
      );
      print('║  📡 URL: $_cachedBackendUrl                       ║');
      print(
        '╚════════════════════════════════════════════════════════════════╝',
      );
      print('');
    } catch (e) {
      print('');
      print(
        '╔════════════════════════════════════════════════════════════════╗',
      );
      print(
        '║  ⚠️  BACKEND DETECTION ERROR                                   ║',
      );
      print('║  Error: $e');
      print(
        '╚════════════════════════════════════════════════════════════════╝',
      );
      print('');

      // Fallback to static URL or localhost
      final staticUrl = _optional(
        'BACKEND_API_URL',
        fallback: 'http://10.0.2.2:5000',
      );
      _cachedBackendUrl = staticUrl.endsWith('/api')
          ? staticUrl.substring(0, staticUrl.length - 4)
          : staticUrl;

      print('[Env] Using fallback: $_cachedBackendUrl');
    }
  }

  /// Refresh backend URL (useful when WiFi changes)
  static Future<void> refreshBackendUrl() async {
    await _detectBackendUrl();
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────
  static String _require(String key) {
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      throw StateError(
        '⚠️  Missing env var "$key".\n'
        'Edit assets/.env and fill in the required credentials.\n',
      );
    }
    return value;
  }

  static String _optional(String key, {String fallback = ''}) =>
      dotenv.env[key] ?? fallback;

  // ─── Backend API ─────────────────────────────────────────────────────────────
  /// Get the backend URL
  /// This URL is automatically detected by scanning the network for the server
  /// Falls back to static URL from .env if detection fails
  static String get backendUrl {
    if (_cachedBackendUrl != null && _cachedBackendUrl!.isNotEmpty) {
      return _cachedBackendUrl!;
    }

    // Fallback if not initialized yet
    final url = _optional('BACKEND_API_URL', fallback: 'http://10.0.2.2:5000');
    return url.endsWith('/api') ? url.substring(0, url.length - 4) : url;
  }

  // ─── Sarvam AI (for voice consultation) ──────────────────────────────────────
  static String get sarvamApiKey => _optional('SARVAM_API_KEY', fallback: '');

  // ─── Zegocloud (for video calling) ───────────────────────────────────────────
  static String get zegocloudAppId => _optional('ZEGOCLOUD_APP_ID', fallback: '1234567890');
  static String get zegocloudAppSign => _optional('ZEGOCLOUD_APP_SIGN', fallback: '');
  static String get zegocloudServerSecret =>
      _optional('ZEGOCLOUD_SERVER_SECRET', fallback: '');
  static String get zegocloudServerUrl => _optional(
    'ZEGOCLOUD_SERVER_URL',
    fallback: 'wss://webliveroom202638537-api.coolzcloud.com/ws',
  );
}
