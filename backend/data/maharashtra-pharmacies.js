/**
 * Maharashtra Pharmacies Database
 * Comprehensive list of pharmacies across major Maharashtra cities
 */

const maharashtraPharmacies = [
  // ══════════════════════════════════════════════════════════════
  // NASHIK
  // ══════════════════════════════════════════════════════════════
  {
    id: 'nash-001',
    name: 'Apollo Pharmacy',
    city: 'Nashik',
    address: 'Shop No. 1, MG Road, Nashik 422001',
    phone: '+91 253 2570123',
    latitude: 20.0063,
    longitude: 73.7789,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'nash-002',
    name: 'MedPlus Pharmacy',
    city: 'Nashik',
    address: 'CBS, College Road, Nashik 422005',
    phone: '+91 253 2511234',
    latitude: 19.9975,
    longitude: 73.7898,
    openingHours: '8:00 AM - 11:00 PM',
    type: 'pharmacy',
  },
  {
    id: 'nash-003',
    name: 'Wellness Forever',
    city: 'Nashik',
    address: 'Shop 4, Dwarka Circle, Nashik Road, Nashik 422101',
    phone: '+91 253 2399876',
    latitude: 20.0104,
    longitude: 73.7749,
    openingHours: '9:00 AM - 10:00 PM',
    type: 'pharmacy',
  },
  {
    id: 'nash-004',
    name: 'PharmEasy Store',
    city: 'Nashik',
    address: 'Gangapur Road, Near Ashoka Mall, Nashik 422013',
    phone: '+91 253 2456789',
    latitude: 20.0080,
    longitude: 73.7850,
    openingHours: '8:00 AM - 10:00 PM',
    type: 'pharmacy',
  },
  {
    id: 'nash-005',
    name: 'Sai Medical',
    city: 'Nashik',
    address: 'Panchavati, Nashik 422003',
    phone: '+91 253 2312345',
    latitude: 20.0180,
    longitude: 73.7720,
    openingHours: '7:00 AM - 11:00 PM',
    type: 'medical',
  },
  {
    id: 'nash-006',
    name: 'Shivam Medical & General Stores',
    city: 'Nashik',
    address: 'Satpur, MIDC, Nashik 422007',
    phone: '+91 253 2378901',
    latitude: 20.0500,
    longitude: 73.7900,
    openingHours: '9:00 AM - 9:00 PM',
    type: 'medical',
  },
  {
    id: 'nash-007',
    name: 'Dadar Medical',
    city: 'Nashik',
    address: 'Canada Corner, Nashik 422005',
    phone: '+91 253 2345678',
    latitude: 19.9990,
    longitude: 73.7810,
    openingHours: '8:00 AM - 10:00 PM',
    type: 'medical',
  },
  {
    id: 'nash-008',
    name: 'LifeCare Pharmacy',
    city: 'Nashik',
    address: 'Sharanpur Road, Nashik 422002',
    phone: '+91 253 2387654',
    latitude: 20.0020,
    longitude: 73.7680,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'nash-009',
    name: 'New Poona Medical',
    city: 'Nashik',
    address: 'Trimbak Road, Nashik 422003',
    phone: '+91 253 2329876',
    latitude: 20.0150,
    longitude: 73.7650,
    openingHours: '7:00 AM - 11:00 PM',
    type: 'medical',
  },
  {
    id: 'nash-010',
    name: '1mg Store',
    city: 'Nashik',
    address: 'Mumbai Naka, Nashik 422001',
    phone: '+91 253 2356789',
    latitude: 19.9950,
    longitude: 73.7760,
    openingHours: '9:00 AM - 10:00 PM',
    type: 'pharmacy',
  },

  // ══════════════════════════════════════════════════════════════
  // DHULE
  // ══════════════════════════════════════════════════════════════
  {
    id: 'dhule-001',
    name: 'City Hospital Pharmacy',
    city: 'Dhule',
    address: 'Sakri Road, Dhule 424001',
    phone: '+91 2562 227890',
    latitude: 20.9014,
    longitude: 74.7749,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'dhule-002',
    name: 'Rajesh Medical',
    city: 'Dhule',
    address: 'Nehru Road, Near ST Stand, Dhule 424001',
    phone: '+91 2562 223456',
    latitude: 20.9017,
    longitude: 74.7777,
    openingHours: '8:00 AM - 10:00 PM',
    type: 'medical',
  },
  {
    id: 'dhule-003',
    name: 'Shree Krishna Medical',
    city: 'Dhule',
    address: 'Station Road, Dhule 424001',
    phone: '+91 2562 229012',
    latitude: 20.9042,
    longitude: 74.7698,
    openingHours: '7:00 AM - 11:00 PM',
    type: 'medical',
  },
  {
    id: 'dhule-004',
    name: 'Apollo Pharmacy',
    city: 'Dhule',
    address: 'Parola Road, Old Dhule, Dhule 424002',
    phone: '+91 2562 225678',
    latitude: 20.8990,
    longitude: 74.7810,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'dhule-005',
    name: 'Sanjeevani Medical & General Stores',
    city: 'Dhule',
    address: 'Deopur, Near Z.P. Office, Dhule 424002',
    phone: '+91 2562 221890',
    latitude: 20.9050,
    longitude: 74.7820,
    openingHours: '8:00 AM - 10:00 PM',
    type: 'medical',
  },
  {
    id: 'dhule-006',
    name: 'MedPlus Pharmacy',
    city: 'Dhule',
    address: 'Wakum Road, Dhule 424001',
    phone: '+91 2562 224567',
    latitude: 20.9025,
    longitude: 74.7765,
    openingHours: '8:00 AM - 11:00 PM',
    type: 'pharmacy',
  },
  {
    id: 'dhule-007',
    name: 'Maharashtra Medical',
    city: 'Dhule',
    address: 'Gandhi Square, Main Road, Dhule 424001',
    phone: '+91 2562 226543',
    latitude: 20.9000,
    longitude: 74.7730,
    openingHours: '7:00 AM - 11:00 PM',
    type: 'medical',
  },
  {
    id: 'dhule-008',
    name: 'Wellness Forever',
    city: 'Dhule',
    address: 'College Road, Near Pawar Corner, Dhule 424001',
    phone: '+91 2562 228765',
    latitude: 20.9035,
    longitude: 74.7710,
    openingHours: '9:00 AM - 10:00 PM',
    type: 'pharmacy',
  },
  {
    id: 'dhule-009',
    name: 'Dhanwantari Medical',
    city: 'Dhule',
    address: 'Lal Baug, Dhule 424002',
    phone: '+91 2562 220987',
    latitude: 20.8975,
    longitude: 74.7785,
    openingHours: '8:00 AM - 9:00 PM',
    type: 'medical',
  },
  {
    id: 'dhule-010',
    name: 'Suyash Medical & Surgicals',
    city: 'Dhule',
    address: 'Shirpur Road, Near Saibaba Mandir, Dhule 424001',
    phone: '+91 2562 225432',
    latitude: 20.9060,
    longitude: 74.7690,
    openingHours: '8:00 AM - 10:00 PM',
    type: 'medical',
  },
  {
    id: 'dhule-011',
    name: 'Navjeevan Pharmacy',
    city: 'Dhule',
    address: 'Azad Chowk, Dhule 424001',
    phone: '+91 2562 222345',
    latitude: 20.9008,
    longitude: 74.7755,  
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'dhule-012',
    name: 'Gurudev Medical & General Stores',
    city: 'Dhule',
    address: 'MIDC Area, Dhule 424001',
    phone: '+91 2562 227123',
    latitude: 20.9080,
    longitude: 74.7800,
    openingHours: '9:00 AM - 9:00 PM',
    type: 'medical',
  },

  // ══════════════════════════════════════════════════════════════
  // AURANGABAD / SAMBHAJINAGAR
  // ══════════════════════════════════════════════════════════════
  {
    id: 'aur-001',
    name: 'Apollo Pharmacy',
    city: 'Aurangabad',
    address: 'Station Road, Aurangabad 431001',
    phone: '+91 240 2335678',
    latitude: 19.8762,
    longitude: 75.3433,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'aur-002',
    name: 'MedPlus',
    city: 'Aurangabad',
    address: 'Nirala Bazaar, Aurangabad 431001',
    phone: '+91 240 2341234',
    latitude: 19.8800,
    longitude: 75.3400,
    openingHours: '8:00 AM - 11:00 PM',
    type: 'pharmacy',
  },
  {
    id: 'aur-003',
    name: 'City Medical',
    city: 'Aurangabad',
    address: 'CIDCO, N-1, Aurangabad 431003',
    phone: '+91 240 2456789',
    latitude: 19.8650,
    longitude: 75.3250,
    openingHours: '9:00 AM - 10:00 PM',
    type: 'medical',
  },
  {
    id: 'aur-004',
    name: 'Wellness Forever',
    city: 'Aurangabad',
    address: 'Jalna Road, Near Baba Petrol Pump, Aurangabad 431001',
    phone: '+91 240 2398765',
    latitude: 19.8780,
    longitude: 75.3520,
    openingHours: '8:00 AM - 10:00 PM',
    type: 'pharmacy',
  },
  {
    id: 'aur-005',
    name: 'Sanjeevani Medical',
    city: 'Aurangabad',
    address: 'Kranti Chowk, Aurangabad 431001',
    phone: '+91 240 2376543',
    latitude: 19.8745,
    longitude: 75.3465,
    openingHours: '7:00 AM - 10:00 PM',
    type: 'medical',
  },
  {
    id: 'aur-006',
    name: 'Lifecare Pharmacy',
    city: 'Aurangabad',
    address: 'TV Centre, Aurangabad 431001',
    phone: '+91 240 2329876',
    latitude: 19.8790,
    longitude: 75.3380,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'aur-007',
    name: 'Shivam Medical & Surgicals',
    city: 'Aurangabad',
    address: 'Beed Bypass Road, Aurangabad 431005',
    phone: '+91 240 2412345',
    latitude: 19.8680,
    longitude: 75.3600,
    openingHours: '8:00 AM - 9:00 PM',
    type: 'medical',
  },
  {
    id: 'aur-008',
    name: 'Medimart Pharmacy',
    city: 'Aurangabad',
    address: 'MGM Circle, Aurangabad 431003',
    phone: '+91 240 2387654',
    latitude: 19.8720,
    longitude: 75.3300,
    openingHours: '9:00 AM - 10:00 PM',
    type: 'pharmacy',
  },

  // ══════════════════════════════════════════════════════════════
  // MUMBAI
  // ══════════════════════════════════════════════════════════════
  {
    id: 'mum-001',
    name: 'Apollo Pharmacy',
    city: 'Mumbai',
    address: 'Dadar West, Mumbai 400028',
    phone: '+91 22 24123456',
    latitude: 19.0176,
    longitude: 72.8400,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'mum-002',
    name: 'MedPlus',
    city: 'Mumbai',
    address: 'Andheri East, Mumbai 400069',
    phone: '+91 22 26834567',
    latitude: 19.1136,
    longitude: 72.8697,
    openingHours: '8:00 AM - 11:00 PM',
    type: 'pharmacy',
  },
  {
    id: 'mum-003',
    name: 'Wellness Forever',
    city: 'Mumbai',
    address: 'Bandra West, Mumbai 400050',
    phone: '+91 22 26451234',
    latitude: 19.0596,
    longitude: 72.8295,
    openingHours: '9:00 AM - 10:00 PM',
    type: 'pharmacy',
  },

  // ══════════════════════════════════════════════════════════════
  // PUNE
  // ══════════════════════════════════════════════════════════════
  {
    id: 'pune-001',
    name: 'Apollo Pharmacy',
    city: 'Pune',
    address: 'FC Road, Pune 411004',
    phone: '+91 20 25678901',
    latitude: 18.5196,
    longitude: 73.8553,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'pune-002',
    name: 'MedPlus',
    city: 'Pune',
    address: 'Kothrud, Pune 411038',
    phone: '+91 20 25432109',
    latitude: 18.5074,
    longitude: 73.8077,
    openingHours: '8:00 AM - 11:00 PM',
    type: 'pharmacy',
  },
  {
    id: 'pune-003',
    name: 'Wellness Forever',
    city: 'Pune',
    address: 'Hinjewadi, Pune 411057',
    phone: '+91 20 22334455',
    latitude: 18.5912,
    longitude: 73.7396,
    openingHours: '9:00 AM - 10:00 PM',
    type: 'pharmacy',
  },

  // ══════════════════════════════════════════════════════════════
  // NAGPUR
  // ══════════════════════════════════════════════════════════════
  {
    id: 'ngp-001',
    name: 'Apollo Pharmacy',
    city: 'Nagpur',
    address: 'Sitabuldi, Nagpur 440012',
    phone: '+91 712 2567890',
    latitude: 21.1458,
    longitude: 79.0882,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'ngp-002',
    name: 'MedPlus',
    city: 'Nagpur',
    address: 'Dharampeth, Nagpur 440010',
    phone: '+91 712 2456789',
    latitude: 21.1466,
    longitude: 79.0764,
    openingHours: '8:00 AM - 11:00 PM',
    type: 'pharmacy',
  },

  // ══════════════════════════════════════════════════════════════
  // KOLHAPUR
  // ══════════════════════════════════════════════════════════════
  {
    id: 'kol-001',
    name: 'Apollo Pharmacy',
    city: 'Kolhapur',
    address: 'Station Road, Kolhapur 416001',
    phone: '+91 231 2654321',
    latitude: 16.7050,
    longitude: 74.2433,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'kol-002',
    name: 'City Medical',
    city: 'Kolhapur',
    address: 'Shahupuri, Kolhapur 416001',
    phone: '+91 231 2678901',
    latitude: 16.6980,
    longitude: 74.2380,
    openingHours: '8:00 AM - 10:00 PM',
    type: 'medical',
  },

  // ══════════════════════════════════════════════════════════════
  // AHMEDNAGAR
  // ══════════════════════════════════════════════════════════════
  {
    id: 'anr-001',
    name: 'Apollo Pharmacy',
    city: 'Ahmednagar',
    address: 'Nagar-Pune Road, Ahmednagar 414001',
    phone: '+91 241 2456789',
    latitude: 19.0948,
    longitude: 74.7480,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'anr-002',
    name: 'Shivam Medical',
    city: 'Ahmednagar',
    address: 'Savedi, Ahmednagar 414003',
    phone: '+91 241 2334455',
    latitude: 19.1012,
    longitude: 74.7380,
    openingHours: '8:00 AM - 10:00 PM',
    type: 'medical',
  },

  // ══════════════════════════════════════════════════════════════
  // SOLAPUR
  // ══════════════════════════════════════════════════════════════
  {
    id: 'sol-001',
    name: 'Apollo Pharmacy',
    city: 'Solapur',
    address: 'Railway Lines, Solapur 413001',
    phone: '+91 217 2312345',
    latitude: 17.6599,
    longitude: 75.9064,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'sol-002',
    name: 'MedPlus',
    city: 'Solapur',
    address: 'Jule Solapur, Solapur 413004',
    phone: '+91 217 2345678',
    latitude: 17.6650,
    longitude: 75.9100,
    openingHours: '8:00 AM - 11:00 PM',
    type: 'pharmacy',
  },

  // ══════════════════════════════════════════════════════════════
  // AMRAVATI
  // ══════════════════════════════════════════════════════════════
  {
    id: 'amr-001',
    name: 'Apollo Pharmacy',
    city: 'Amravati',
    address: 'Rajkamal Chowk, Amravati 444601',
    phone: '+91 721 2567890',
    latitude: 20.9374,
    longitude: 77.7796,
    openingHours: '24 hours',
    type: 'pharmacy',
  },
  {
    id: 'amr-002',
    name: 'City Medical',
    city: 'Amravati',
    address: 'Camp Area, Amravati 444602',
    phone: '+91 721 2456789',
    latitude: 20.9320,
    longitude: 77.7500,
    openingHours: '8:00 AM - 10:00 PM',
    type: 'medical',
  },
];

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

  return R * c;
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

/**
 * Find pharmacies near given coordinates
 */
function findNearbyPharmacies(latitude, longitude, radiusMeters = 10000) {
  const nearby = maharashtraPharmacies
    .map(pharmacy => {
      const distance = calculateDistance(
        latitude,
        longitude,
        pharmacy.latitude,
        pharmacy.longitude
      );
      
      return {
        ...pharmacy,
        distance: Math.round(distance),
        distanceText: formatDistance(distance),
      };
    })
    .filter(pharmacy => pharmacy.distance <= radiusMeters)
    .sort((a, b) => a.distance - b.distance)
    .slice(0, 50);

  return nearby;
}

module.exports = {
  maharashtraPharmacies,
  findNearbyPharmacies,
};
