#!/usr/bin/env node

/**
 * Network Connectivity Test Script
 * 
 * This script helps diagnose network connectivity issues between
 * the Flutter app and the Node.js backend server.
 * 
 * Usage: node test-connectivity.js
 */

const os = require('os');
const http = require('http');

console.log(`
╔════════════════════════════════════════════════════════════════╗
║                                                                ║
║        🔍 NETWORK CONNECTIVITY DIAGNOSTIC                      ║
║                                                                ║
╚════════════════════════════════════════════════════════════════╝
`);

// 1. Show all network interfaces
console.log('📡 Network Interfaces:');
const networkInterfaces = os.networkInterfaces();

for (const interfaceName in networkInterfaces) {
  const interfaces = networkInterfaces[interfaceName];
  
  for (const iface of interfaces) {
    if (iface.family === 'IPv4') {
      const type = iface.internal ? '(Internal)' : '(External)';
      console.log(`   ${interfaceName}: ${iface.address} ${type}`);
      
      if (!iface.internal) {
        console.log(`      ✓ Flutter App should use: http://${iface.address}:5000`);
      }
    }
  }
}

console.log('');

// 2. Test if port 5000 is available or in use
const testPort = (port) => {
  return new Promise((resolve) => {
    const server = http.createServer();
    
    server.once('error', (err) => {
      if (err.code === 'EADDRINUSE') {
        resolve({ available: false, inUse: true });
      } else {
        resolve({ available: false, inUse: false, error: err.message });
      }
    });

    server.once('listening', () => {
      server.close();
      resolve({ available: true, inUse: false });
    });

    server.listen(port, '0.0.0.0');
  });
};

(async () => {
  console.log('🔌 Port Status:');
  const result = await testPort(5000);
  
  if (result.inUse) {
    console.log('   ✅ Port 5000 is IN USE (Backend server is likely running)');
  } else if (result.available) {
    console.log('   ⚠️  Port 5000 is AVAILABLE (Backend server is NOT running)');
    console.log('      Run: npm start');
  } else {
    console.log(`   ❌ Port 5000 error: ${result.error}`);
  }

  console.log('');

  // 3. Show recommendations
  console.log('💡 Recommendations:');
  console.log('');
  console.log('   FOR BACKEND:');
  console.log('   • Server must bind to 0.0.0.0 (all interfaces) ✓ Already configured');
  console.log('   • Port 5000 must be open in firewall');
  console.log('   • Run: npm start');
  console.log('');
  console.log('   FOR FLUTTER APP:');
  console.log('   • Phone and laptop must be on SAME WiFi network');
  console.log('   • App will automatically detect backend IP');
  console.log('   • If detection fails, check WiFi permissions in AndroidManifest.xml');
  console.log('');
  console.log('   TO UPDATE .ENV FILE (optional fallback):');
  
  // Find the first non-internal IPv4 address
  let recommendedIP = 'localhost';
  for (const interfaceName in networkInterfaces) {
    const interfaces = networkInterfaces[interfaceName];
    for (const iface of interfaces) {
      if (iface.family === 'IPv4' && !iface.internal) {
        recommendedIP = iface.address;
        break;
      }
    }
    if (recommendedIP !== 'localhost') break;
  }
  
  console.log(`   • Edit: flutter_application_1/assets/.env`);
  console.log(`   • Set: BACKEND_API_URL=http://${recommendedIP}:5000/api`);
  console.log('');
  console.log('╔════════════════════════════════════════════════════════════════╗');
  console.log('║  ✅ Diagnostic Complete                                        ║');
  console.log('╚════════════════════════════════════════════════════════════════╝');
  console.log('');
})();
