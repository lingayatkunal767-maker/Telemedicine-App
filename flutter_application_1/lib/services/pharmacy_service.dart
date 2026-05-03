import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/env.dart';

/// Pharmacy model - represents a pharmacy location
class Pharmacy {
  final String id;
  final String name;
  final String address;
  final String? phone;
  final String? openingHours;
  final String? website;
  final double? latitude;
  final double? longitude;
  final int distance; // Distance in meters
  final String distanceText; // Human-readable distance (e.g., "1.5 km")

  Pharmacy({
    required this.id,
    required this.name,
    required this.address,
    this.phone,
    this.openingHours,
    this.website,
    this.latitude,
    this.longitude,
    required this.distance,
    required this.distanceText,
  });

  factory Pharmacy.fromJson(Map<String, dynamic> json) {
    return Pharmacy(
      id: json['id']?.toString() ?? '',
      name: json['name'] ?? 'Unnamed Pharmacy',
      address: json['address'] ?? 'Address not available',
      phone: json['phone'],
      openingHours: json['openingHours'],
      website: json['website'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      distance: json['distance'] ?? 0,
      distanceText: json['distanceText'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'openingHours': openingHours,
      'website': website,
      'latitude': latitude,
      'longitude': longitude,
      'distance': distance,
      'distanceText': distanceText,
    };
  }
}

/// Pharmacy Service - Fetches nearby pharmacies from backend API
class PharmacyService {
  /// Get nearby pharmacies based on user's location
  ///
  /// [latitude] - User's current latitude
  /// [longitude] - User's current longitude
  /// [radius] - Search radius in meters (default: 3000m = 3km)
  static Future<List<Pharmacy>> getNearbyPharmacies({
    required double latitude,
    required double longitude,
    int radius = 3000,
  }) async {
    try {
      print(
        '[PharmacyService] Fetching pharmacies near ($latitude, $longitude) within ${radius}m',
      );

      final url = Uri.parse(
        '${Env.backendUrl}/api/pharmacies/nearby?latitude=$latitude&longitude=$longitude&radius=$radius',
      );

      final response = await http
          .get(url, headers: {'Content-Type': 'application/json'})
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception('Request timeout - please check your connection');
            },
          );

      print('[PharmacyService] Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['success'] == true) {
          final pharmaciesList = data['pharmacies'] as List;
          final pharmacies = pharmaciesList
              .map((json) => Pharmacy.fromJson(json))
              .toList();

          print('[PharmacyService] Found ${pharmacies.length} pharmacies');
          return pharmacies;
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch pharmacies');
        }
      } else if (response.statusCode == 400) {
        final error = json.decode(response.body);
        throw Exception(error['message'] ?? 'Invalid request');
      } else if (response.statusCode == 504) {
        throw Exception('Request timeout - please try again');
      } else {
        throw Exception('Failed to fetch pharmacies (${response.statusCode})');
      }
    } catch (e) {
      print('[PharmacyService] Error: $e');
      rethrow;
    }
  }

  /// Check if location permissions are granted and location services are enabled
  /// This is a placeholder - actual implementation depends on location package
  static Future<bool> checkLocationPermission() async {
    // TODO: Implement actual permission check
    return true;
  }

  /// Request location permissions if not already granted
  /// This is a placeholder - actual implementation depends on location package
  static Future<bool> requestLocationPermission() async {
    // TODO: Implement actual permission request
    return true;
  }

  /// Get current device location
  /// This is a placeholder - actual implementation depends on location package
  /// Returns [latitude, longitude] or null if unavailable
  static Future<List<double>?> getCurrentLocation() async {
    // TODO: Implement actual location fetching
    // For now, return null to indicate implementation needed
    return null;
  }
}
