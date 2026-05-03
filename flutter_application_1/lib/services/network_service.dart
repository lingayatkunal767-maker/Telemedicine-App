import 'dart:io';
import 'package:network_info_plus/network_info_plus.dart';

/// Network Service - Dynamically detect WiFi IP address
///
/// This service automatically detects the current device's IP address
/// on the local network, which is useful when the backend server
/// is running on the same network but the IP changes (e.g., different WiFi)
class NetworkService {
  static final NetworkInfo _networkInfo = NetworkInfo();

  /// Get the current WiFi IP address of this device
  /// Returns null if not connected to WiFi or unable to get IP
  static Future<String?> getWifiIPAddress() async {
    try {
      final wifiIP = await _networkInfo.getWifiIP();
      if (wifiIP != null && wifiIP.isNotEmpty) {
        print('[NetworkService] Device WiFi IP: $wifiIP');
        return wifiIP;
      }
      return null;
    } catch (e) {
      print('[NetworkService] Error getting WiFi IP: $e');
      return null;
    }
  }

  /// Get the WiFi network name (SSID)
  static Future<String?> getWifiName() async {
    try {
      final wifiName = await _networkInfo.getWifiName();
      if (wifiName != null && wifiName.isNotEmpty) {
        // Remove quotes if present (iOS adds quotes)
        return wifiName.replaceAll('"', '');
      }
      return null;
    } catch (e) {
      print('[NetworkService] Error getting WiFi name: $e');
      return null;
    }
  }

  /// Scan local network to find the backend server
  ///
  /// This method scans the entire subnet to find the backend server
  /// Returns as soon as the first server is found
  ///
  /// [port] - The port the backend server is running on (default: 5000)
  /// [timeout] - Connection timeout per IP (default: 3 seconds)
  ///
  /// Returns the IP address of the backend server if found, null otherwise
  static Future<String?> findBackendServer({
    int port = 5000,
    Duration timeout = const Duration(seconds: 3),
  }) async {
    try {
      // Get the device's WiFi IP
      final deviceIP = await getWifiIPAddress();
      if (deviceIP == null) {
        print('[NetworkService] ❌ Not connected to WiFi');
        return null;
      }

      print('[NetworkService] 📱 Device IP: $deviceIP');

      // Extract the network subnet (e.g., "192.168.0" from "192.168.0.103")
      final parts = deviceIP.split('.');
      if (parts.length != 4) {
        print('[NetworkService] ❌ Invalid IP format: $deviceIP');
        return null;
      }

      final subnet = '${parts[0]}.${parts[1]}.${parts[2]}';
      print('[NetworkService] 🔍 Scanning subnet: $subnet.x on port $port');

      // Build comprehensive list of IPs to scan (entire subnet)
      final scanIPs = <String>[];

      // Priority IPs first (router, common ranges)
      final priorityIPs = [
        1, 254, 2, // Router/gateway
        ...List.generate(11, (i) => 100 + i), // 100-110
        ...List.generate(19, (i) => 2 + i), // 2-20
        ...List.generate(11, (i) => 50 + i), // 50-60
        ...List.generate(11, (i) => 200 + i), // 200-210
      ];

      // Add remaining IPs
      final remainingIPs = <int>[];
      for (int i = 1; i <= 254; i++) {
        if (!priorityIPs.contains(i) && '$subnet.$i' != deviceIP) {
          remainingIPs.add(i);
        }
      }

      scanIPs.addAll(priorityIPs.map((i) => '$subnet.$i'));
      scanIPs.addAll(remainingIPs.map((i) => '$subnet.$i'));
      scanIPs.removeWhere((ip) => ip == deviceIP);

      print(
        '[NetworkService] Scanning ${scanIPs.length} addresses (priority first)...',
      );

      // Scan in batches for faster detection
      const batchSize = 20;
      for (int i = 0; i < scanIPs.length; i += batchSize) {
        final batch = scanIPs.skip(i).take(batchSize).toList();
        print(
          '[NetworkService] 🔎 Testing batch ${(i ~/ batchSize) + 1}/${(scanIPs.length / batchSize).ceil()}...',
        );

        // Test batch in parallel
        final results = await Future.wait(
          batch.map((ip) => _testConnection(ip, port, timeout)),
          eagerError: false,
        );

        // Check if any succeeded
        for (var j = 0; j < results.length; j++) {
          if (results[j] != null) {
            print('[NetworkService] ✅ Backend found at: ${results[j]}:$port');
            return results[j];
          }
        }
      }

      print('[NetworkService] ❌ No backend found on subnet $subnet.x');
      return null;
    } catch (e) {
      print('[NetworkService] ❌ Error finding backend: $e');
      return null;
    }
  }

  /// Test connection to a specific IP and port
  static Future<String?> _testConnection(
    String ip,
    int port,
    Duration timeout,
  ) async {
    try {
      final socket = await Socket.connect(ip, port, timeout: timeout);
      socket.destroy();
      print('[NetworkService] ✓ Found: $ip');
      return ip; // Success!
    } catch (e) {
      return null; // Failed
    }
  }

  /// Get the optimal backend URL with automatic network detection
  ///
  /// This method automatically finds the backend server:
  /// 1. First tests static IP from .env if provided (fastest if available)
  /// 2. Scans the local network for backend on port 5000
  /// 3. Finally uses localhost for emulator
  ///
  /// [staticIP] - Optional static IP from .env (tested first for speed)
  /// [port] - Backend server port (default: 5000)
  ///
  /// Returns the complete backend URL (e.g., "http://192.168.0.103:5000")
  static Future<String> getBackendUrl({
    String? staticIP,
    int port = 5000,
  }) async {
    print('[NetworkService] 🔍 Detecting backend server...');

    // PRIORITY 1: Test static IP from .env first (fastest if it works)
    if (staticIP != null && staticIP.isNotEmpty) {
      String? testIP;

      // Extract IP if it's a full URL
      if (staticIP.startsWith('http://') || staticIP.startsWith('https://')) {
        final uri = Uri.parse(staticIP);
        if (uri.host.isNotEmpty &&
            !uri.host.contains('localhost') &&
            !uri.host.contains('10.0.2.2')) {
          testIP = uri.host;
        }
      } else if (!staticIP.contains('localhost') &&
          !staticIP.contains('10.0.2.2')) {
        testIP = staticIP;
      }

      // Quick test of static IP (2 second timeout)
      if (testIP != null) {
        print('[NetworkService] ⚡ Testing static IP: $testIP');
        final result = await _testConnection(
          testIP,
          port,
          const Duration(seconds: 2),
        );
        if (result != null) {
          print('[NetworkService] ✅ Static IP works! http://$testIP:$port');
          return 'http://$testIP:$port';
        } else {
          print('[NetworkService] ⚠️  Static IP failed, scanning network...');
        }
      }
    }

    // PRIORITY 2: Scan the network (works when IP changes)
    print('[NetworkService] 🌐 Starting full network scan...');
    final detectedIP = await findBackendServer(port: port);

    if (detectedIP != null) {
      print('[NetworkService] ✅ Found via scan: http://$detectedIP:$port');
      return 'http://$detectedIP:$port';
    }

    // PRIORITY 3: Emulator localhost (last resort)
    print(
      '[NetworkService] ⚠️  Using emulator localhost (no backend detected)',
    );
    return 'http://10.0.2.2:$port';
  }

  /// Check if connected to WiFi
  static Future<bool> isConnectedToWifi() async {
    try {
      final wifiIP = await getWifiIPAddress();
      return wifiIP != null;
    } catch (e) {
      return false;
    }
  }

  /// Get network information summary
  static Future<Map<String, String?>> getNetworkInfo() async {
    return {
      'wifiIP': await getWifiIPAddress(),
      'wifiName': await getWifiName(),
    };
  }
}
