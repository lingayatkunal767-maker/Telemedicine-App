import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_application_1/services/pharmacy_service.dart';

class NearbyPharmaciesScreen extends StatefulWidget {
  const NearbyPharmaciesScreen({super.key});

  @override
  State<NearbyPharmaciesScreen> createState() => _NearbyPharmaciesScreenState();
}

class _NearbyPharmaciesScreenState extends State<NearbyPharmaciesScreen> {
  List<Pharmacy> _pharmacies = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _selectedRadius = 3000; // Default 3km

  @override
  void initState() {
    super.initState();
    _loadNearbyPharmacies();
  }

  /// Load pharmacies based on current location
  Future<void> _loadNearbyPharmacies() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception(
          'Location permissions are permanently denied. Please enable in settings.',
        );
      }

      // Get current location
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      debugPrint(
        '[NearbyPharmacies] Current location: (${position.latitude}, ${position.longitude})',
      );

      // Fetch pharmacies
      final pharmacies = await PharmacyService.getNearbyPharmacies(
        latitude: position.latitude,
        longitude: position.longitude,
        radius: _selectedRadius,
      );

      if (mounted) {
        setState(() {
          _pharmacies = pharmacies;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('[NearbyPharmacies] Error: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    }
  }

  /// Open maps app with pharmacy location
  Future<void> _openInMaps(Pharmacy pharmacy) async {
    if (pharmacy.latitude == null || pharmacy.longitude == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Location not available for this pharmacy'),
        ),
      );
      return;
    }

    // Use geo: scheme for better Android compatibility
    final url =
        'geo:${pharmacy.latitude},${pharmacy.longitude}?q=${pharmacy.latitude},${pharmacy.longitude}(${Uri.encodeComponent(pharmacy.name)})';

    try {
      final uri = Uri.parse(url);
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      // Fallback to Google Maps web URL
      try {
        final webUrl =
            'https://www.google.com/maps/dir/?api=1&destination=${pharmacy.latitude},${pharmacy.longitude}';
        final webUri = Uri.parse(webUrl);
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      } catch (e2) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Could not open maps: $e2')));
        }
      }
    }
  }

  /// Make phone call to pharmacy
  Future<void> _makePhoneCall(String phoneNumber) async {
    // Clean phone number (remove spaces, dashes, etc.)
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final url = 'tel:$cleanNumber';
    try {
      final uri = Uri.parse(url);
      await launchUrl(uri);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not make call: $e')));
      }
    }
  }

  /// Format phone number for display (remove country code for cleaner look)
  String _formatPhoneDisplay(String? phone) {
    if (phone == null) return '';

    // Remove +91 country code and clean spaces
    String cleaned = phone.replaceAll('+91', '').trim();
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), '');

    // Indian landline: 4-digit STD + 6-7 digit local (total 10-11 digits)
    // Indian mobile: 10 digits starting with 6-9

    if (cleaned.length == 10) {
      // Check if it's a mobile number (starts with 6-9)
      if (cleaned.startsWith(RegExp(r'[6-9]'))) {
        // Mobile: Format as XXXXX XXXXX
        return '${cleaned.substring(0, 5)} ${cleaned.substring(5)}';
      } else {
        // Landline: Format as XXXX XXXXXX (STD code + local)
        return '${cleaned.substring(0, 4)} ${cleaned.substring(4)}';
      }
    } else if (cleaned.length == 11) {
      // Landline with longer local: XXXX XXXXXXX
      return '${cleaned.substring(0, 4)} ${cleaned.substring(4)}';
    }

    // Return cleaned version if can't parse
    return cleaned;
  }

  /// Open website in browser
  Future<void> _openWebsite(String website) async {
    try {
      final uri = Uri.parse(website);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Could not open website');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not open website: $e')));
      }
    }
  }

  /// Show radius selection dialog
  void _showRadiusDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Search Radius'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<int>(
              title: const Text('1 km'),
              value: 1000,
              groupValue: _selectedRadius,
              onChanged: (value) {
                setState(() {
                  _selectedRadius = value!;
                });
                Navigator.pop(context);
                _loadNearbyPharmacies();
              },
            ),
            RadioListTile<int>(
              title: const Text('3 km'),
              value: 3000,
              groupValue: _selectedRadius,
              onChanged: (value) {
                setState(() {
                  _selectedRadius = value!;
                });
                Navigator.pop(context);
                _loadNearbyPharmacies();
              },
            ),
            RadioListTile<int>(
              title: const Text('5 km'),
              value: 5000,
              groupValue: _selectedRadius,
              onChanged: (value) {
                setState(() {
                  _selectedRadius = value!;
                });
                Navigator.pop(context);
                _loadNearbyPharmacies();
              },
            ),
            RadioListTile<int>(
              title: const Text('10 km'),
              value: 10000,
              groupValue: _selectedRadius,
              onChanged: (value) {
                setState(() {
                  _selectedRadius = value!;
                });
                Navigator.pop(context);
                _loadNearbyPharmacies();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nearby Pharmacies'),
        elevation: 0,
        backgroundColor: const Color(0xFF1565C0),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip: 'Search Radius',
            onPressed: _showRadiusDialog,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _loadNearbyPharmacies,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        key: ValueKey('loading'),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Finding nearby pharmacies...'),
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        key: const ValueKey('error'),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadNearbyPharmacies,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_pharmacies.isEmpty) {
      return Center(
        key: const ValueKey('empty'),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.local_pharmacy_outlined,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              const Text(
                'No pharmacies found nearby',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Try increasing the search radius',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _showRadiusDialog,
                icon: const Icon(Icons.tune),
                label: const Text('Change Radius'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1565C0),
                  foregroundColor: Colors.white,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Search info header
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.grey[100],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Found ${_pharmacies.length} pharmacies',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Chip(
                label: Text(
                  'Within ${(_selectedRadius / 1000).toStringAsFixed(0)} km',
                  style: const TextStyle(fontSize: 12),
                ),
                backgroundColor: const Color(0xFF1565C0),
                labelStyle: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        // Pharmacy list
        Expanded(
          child: ListView.builder(
            itemCount: _pharmacies.length,
            itemBuilder: (context, index) {
              return _buildPharmacyCard(_pharmacies[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPharmacyCard(Pharmacy pharmacy) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pharmacy name and distance
            Row(
              children: [
                const Icon(
                  Icons.local_pharmacy,
                  color: Color(0xFF1565C0),
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pharmacy.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on,
                            size: 14,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            pharmacy.distanceText,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Address
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.place_outlined, size: 18, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    pharmacy.address,
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                ),
              ],
            ),
            // Phone number
            if (pharmacy.phone != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.phone_outlined, size: 18, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    _formatPhoneDisplay(pharmacy.phone),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
            // Opening hours
            if (pharmacy.openingHours != null) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.access_time, size: 18, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      pharmacy.openingHours!,
                      style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            // Action buttons
            Row(
              children: [
                // Directions button
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openInMaps(pharmacy),
                    icon: const Icon(Icons.directions, size: 18),
                    label: const Text('Directions'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1565C0),
                      side: const BorderSide(color: Color(0xFF1565C0)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Call button
                if (pharmacy.phone != null)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _makePhoneCall(pharmacy.phone!),
                      icon: const Icon(Icons.phone, size: 18),
                      label: const Text('Call'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                // Website button
                if (pharmacy.website != null) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: () => _openWebsite(pharmacy.website!),
                    icon: const Icon(Icons.language),
                    tooltip: 'Website',
                    color: const Color(0xFF1565C0),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
