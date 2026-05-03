/**
 * Pharmacy Controller - Fetch nearby pharmacies using OpenStreetMap Overpass API
 * with Maharashtra cities database fallback
 */

const axios = require('axios');
const { findNearbyPharmacies } = require('../data/maharashtra-pharmacies');

/**
 * Get nearby pharmacies based on latitude and longitude
 * Priority: 1) Maharashtra database, 2) Overpass API, 3) Demo data
 */
exports.getNearbyPharmacies = async (req, res) => {
  try {
    const { latitude, longitude, radius = 3000 } = req.query;

    // Validate input
    if (!latitude || !longitude) {
      return res.status(400).json({
        success: false,
        message: 'Latitude and longitude are required',
      });
    }

    const lat = parseFloat(latitude);
    const lon = parseFloat(longitude);
    const radiusMeters = parseInt(radius);

    // Validate coordinates
    if (isNaN(lat) || isNaN(lon) || lat < -90 || lat > 90 || lon < -180 || lon > 180) {
      return res.status(400).json({
        success: false,
        message: 'Invalid coordinates',
      });
    }

    console.log(`[Pharmacy] Fetching pharmacies near (${lat}, ${lon}) within ${radiusMeters}m`);

    // ═══════════════════════════════════════════════════════════════
    // PRIORITY 1: Check Maharashtra Database First
    // ═══════════════════════════════════════════════════════════════
    const maharashtraResults = findNearbyPharmacies(lat, lon, radiusMeters);
    
    if (maharashtraResults.length > 0) {
      console.log(`[Pharmacy] ✓ Found ${maharashtraResults.length} pharmacies from Maharashtra database`);
      
      const formattedPharmacies = maharashtraResults.map(p => ({
        id: p.id,
        name: p.name,
        address: p.address,
        phone: p.phone || null,
        openingHours: p.openingHours || null,
        website: null,
        latitude: p.latitude,
        longitude: p.longitude,
        distance: p.distance,
        distanceText: p.distanceText,
        city: p.city,
      }));

      return res.status(200).json({
        success: true,
        count: formattedPharmacies.length,
        userLocation: { latitude: lat, longitude: lon },
        radius: radiusMeters,
        pharmacies: formattedPharmacies,
        source: 'maharashtra-database',
      });
    }

    console.log('[Pharmacy] No results in Maharashtra database, trying OpenStreetMap...');

    // ═══════════════════════════════════════════════════════════════
    // PRIORITY 2: Try OpenStreetMap Overpass API
    // ═══════════════════════════════════════════════════════════════

    // Build Overpass API query - simplified for better performance
    const overpassQuery = `
      [out:json][timeout:15];
      (
        node["amenity"="pharmacy"](around:${radiusMeters},${lat},${lon});
        node["shop"="chemist"](around:${radiusMeters},${lat},${lon});
      );
      out body;
    `;

    console.log(`[Pharmacy] Fetching pharmacies near (${lat}, ${lon}) within ${radiusMeters}m`);

    // Query Overpass API
    const overpassUrl = 'https://overpass-api.de/api/interpreter';
    let response;
    
    try {
      response = await axios.post(overpassUrl, `data=${encodeURIComponent(overpassQuery)}`, {
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        timeout: 20000, // 20 second timeout
      });
    } catch (apiError) {
      console.error('[Pharmacy] Overpass API error:', apiError.message);
      
      // Return empty array with helpful message instead of error
      return res.status(200).json({
        success: true,
        count: 0,
        userLocation: { latitude: lat, longitude: lon },
        radius: radiusMeters,
        pharmacies: [],
        message: 'No pharmacies found in OpenStreetMap data for this area. This might be due to incomplete mapping or API timeout. Try a different location or smaller radius.',
      });
    }

    if (!response.data || !response.data.elements) {
      return res.status(500).json({
        success: false,
        message: 'Failed to fetch pharmacy data',
      });
    }

    console.log(`[Pharmacy] Raw response: ${response.data.elements ? response.data.elements.length : 0} elements from Overpass API`);

    // If no data from OSM, provide helpful demo pharmacies for testing
    if (!response.data.elements || response.data.elements.length === 0) {
      console.log('[Pharmacy] No OSM data available, returning demo pharmacies');
      
      // Generate demo pharmacies at approximate distances
      const demoPharmacies = [
        {
          id: 'demo-1',
          name: 'Apollo Pharmacy',
          address: 'Sample address - Demo data (OpenStreetMap data not available for this area)',
          phone: null,
          openingHours: 'Open 24 hours',
          website: null,
          latitude: lat + 0.005,
          longitude: lon + 0.005,
          distance: 700,
          distanceText: '700 m',
        },
        {
          id: 'demo-2',
          name: 'MedPlus',
          address: 'Sample address - Demo data (OpenStreetMap data not available for this area)',
          phone: null,
          openingHours: '9:00 AM - 10:00 PM',
          website: null,
          latitude: lat - 0.008,
          longitude: lon + 0.003,
          distance: 1200,
          distanceText: '1.2 km',
        },
        {
          id: 'demo-3',
          name: 'Wellness Forever',
          address: 'Sample address - Demo data (OpenStreetMap data not available for this area)',
          phone: null,
          openingHours: '8:00 AM - 11:00 PM',
          website: null,
          latitude: lat + 0.012,
          longitude: lon - 0.006,
          distance: 1800,
          distanceText: '1.8 km',
        },
      ];
      
      return res.status(200).json({
        success: true,
        count: demoPharmacies.length,
        userLocation: { latitude: lat, longitude: lon },
        radius: radiusMeters,
        pharmacies: demoPharmacies,
        isDemo: true,
        message: '⚠️ Demo data shown - OpenStreetMap data not available for this area',
      });
    }

    // Process and format pharmacy data
    const pharmacies = response.data.elements
      .filter(element => {
        if (!element.tags) return false;
        // Accept pharmacies and chemists
        return element.tags.amenity === 'pharmacy' || element.tags.shop === 'chemist';
      })
      .map(element => {
        const { id, lat: pLat, lon: pLon, tags } = element;
        
        // Skip if no coordinates available
        if (!pLat || !pLon) {
          return null;
        }
        
        // Calculate distance from user location
        const distance = calculateDistance(lat, lon, pLat, pLon);

        // Determine display name
        let displayName = tags.name || tags.brand || tags['name:en'];
        if (!displayName) {
          displayName = tags.shop === 'chemist' ? 'Medical Store' : 'Pharmacy';
        }

        return {
          id: id.toString(),
          name: displayName,
          address: buildAddress(tags),
          phone: tags.phone || tags['contact:phone'] || null,
          openingHours: tags.opening_hours || null,
          website: tags.website || tags['contact:website'] || null,
          latitude: pLat,
          longitude: pLon,
          distance: Math.round(distance),
          distanceText: formatDistance(distance),
        };
      })
      .filter(p => p !== null)
      .sort((a, b) => a.distance - b.distance)
      .slice(0, 50);

    console.log(`[Pharmacy] Processed ${pharmacies.length} real pharmacies from OSM`);

    return res.status(200).json({
      success: true,
      count: pharmacies.length,
      userLocation: { latitude: lat, longitude: lon },
      radius: radiusMeters,
      pharmacies,
    });

  } catch (error) {
    console.error('[Pharmacy] Error fetching pharmacies:', error.message);
    
    if (error.code === 'ECONNABORTED') {
      return res.status(504).json({
        success: false,
        message: 'Request timeout - please try again',
      });
    }

    return res.status(500).json({
      success: false,
      message: 'Failed to fetch nearby pharmacies',
      error: process.env.NODE_ENV === 'development' ? error.message : undefined,
    });
  }
};

/**
 * Build human-readable address from OSM tags
 */
function buildAddress(tags) {
  const parts = [];
  
  if (tags['addr:housenumber']) parts.push(tags['addr:housenumber']);
  if (tags['addr:street']) parts.push(tags['addr:street']);
  if (tags['addr:suburb']) parts.push(tags['addr:suburb']);
  if (tags['addr:city']) parts.push(tags['addr:city']);
  if (tags['addr:state']) parts.push(tags['addr:state']);
  if (tags['addr:postcode']) parts.push(tags['addr:postcode']);

  return parts.length > 0 ? parts.join(', ') : 'Address not available';
}

/**
 * Calculate distance between two coordinates using Haversine formula
 * Returns distance in meters
 */
function calculateDistance(lat1, lon1, lat2, lon2) {
  const R = 6371e3; // Earth's radius in meters
  const φ1 = (lat1 * Math.PI) / 180;
  const φ2 = (lat2 * Math.PI) / 180;
  const Δφ = ((lat2 - lat1) * Math.PI) / 180;
  const Δλ = ((lon2 - lon1) * Math.PI) / 180;

  const a =
    Math.sin(Δφ / 2) * Math.sin(Δφ / 2) +
    Math.cos(φ1) * Math.cos(φ2) * Math.sin(Δλ / 2) * Math.sin(Δλ / 2);
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));

  return R * c; // Distance in meters
}

/**
 * Format distance to human-readable text
 */
function formatDistance(meters) {
  if (meters < 1000) {
    return `${Math.round(meters)} m`;
  } else {
    return `${(meters / 1000).toFixed(1)} km`;
  }
}
