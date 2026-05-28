import 'dart:math';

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
  static final List<Pharmacy> _seedPharmacies = [
    Pharmacy(
      id: 'pharma_001',
      name: 'CityCare Pharmacy',
      address: 'Civil Lines, Nagpur, Maharashtra',
      phone: '+91 98220 11223',
      openingHours: '9:00 AM - 10:00 PM',
      website: 'https://example.com/citycare',
      latitude: 21.1458,
      longitude: 79.0882,
      distance: 0,
      distanceText: '',
    ),
    Pharmacy(
      id: 'pharma_002',
      name: 'HealthPlus Medicals',
      address: 'Dharampeth, Nagpur, Maharashtra',
      phone: '+91 99218 33445',
      openingHours: '8:00 AM - 11:00 PM',
      website: 'https://example.com/healthplus',
      latitude: 21.1498,
      longitude: 79.0728,
      distance: 0,
      distanceText: '',
    ),
    Pharmacy(
      id: 'pharma_003',
      name: 'Apollo Pharmacy',
      address: 'Sitabuldi, Nagpur, Maharashtra',
      phone: '+91 71224 55667',
      openingHours: '24 Hours',
      website: 'https://www.apollopharmacy.in',
      latitude: 21.1300,
      longitude: 79.0970,
      distance: 0,
      distanceText: '',
    ),
    Pharmacy(
      id: 'pharma_004',
      name: 'Wellness Medicos',
      address: 'Ramdaspeth, Nagpur, Maharashtra',
      phone: '+91 99757 77889',
      openingHours: '9:30 AM - 9:30 PM',
      website: 'https://example.com/wellness',
      latitude: 21.1600,
      longitude: 79.0800,
      distance: 0,
      distanceText: '',
    ),
    Pharmacy(
      id: 'pharma_005',
      name: 'Medico Mart',
      address: 'Ajni, Nagpur, Maharashtra',
      phone: '+91 94033 90123',
      openingHours: '9:00 AM - 10:00 PM',
      latitude: 21.1200,
      longitude: 79.0600,
      distance: 0,
      distanceText: '',
    ),
    Pharmacy(
      id: 'pharma_006',
      name: 'CarePoint Pharmacy',
      address: 'Sadar, Nagpur, Maharashtra',
      phone: '+91 94220 44556',
      openingHours: '8:30 AM - 10:30 PM',
      latitude: 21.1700,
      longitude: 79.1050,
      distance: 0,
      distanceText: '',
    ),
  ];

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
    final results = <Pharmacy>[];

    for (final p in _seedPharmacies) {
      if (p.latitude == null || p.longitude == null) continue;
      final meters = _distanceMeters(
        latitude,
        longitude,
        p.latitude!,
        p.longitude!,
      );
      if (meters <= radius) {
        results.add(_withDistance(p, meters));
      }
    }

    results.sort((a, b) => a.distance.compareTo(b.distance));
    return results;
  }

  static Pharmacy _withDistance(Pharmacy base, double meters) {
    final distanceMeters = meters.round();
    return Pharmacy(
      id: base.id,
      name: base.name,
      address: base.address,
      phone: base.phone,
      openingHours: base.openingHours,
      website: base.website,
      latitude: base.latitude,
      longitude: base.longitude,
      distance: distanceMeters,
      distanceText: _formatDistance(meters),
    );
  }

  static String _formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    final km = meters / 1000.0;
    return '${km.toStringAsFixed(1)} km';
  }

  static double _distanceMeters(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const earthRadius = 6371000.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) *
            cos(_toRadians(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadius * c;
  }

  static double _toRadians(double degrees) => degrees * (pi / 180.0);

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
