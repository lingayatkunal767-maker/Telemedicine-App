# 🌐 Dynamic IP Network Detection - Setup & Troubleshooting

## Overview

The app now **automatically detects your backend server** on the local network. No need to manually update IP addresses when switching WiFi networks!

## How It Works

### 1. **Backend Server** (Node.js)
- Binds to `0.0.0.0` (all network interfaces)
- Listens on port `5000`
- Accessible from any device on the same WiFi network

### 2. **Flutter App** (Auto-Detection)
When the app starts:
1. ⚡ **Tests static IP** from `.env` (if provided) - 1 second
2. 🌐 **Scans WiFi subnet** for backend on port 5000 - 2 seconds
3. 📱 **Falls back** to emulator localhost if needed

### 3. **Detection Process**
```
Device IP: 192.168.1.105
Subnet: 192.168.1.x

Tests in parallel:
✓ 192.168.1.1 (router)
✓ 192.168.1.100-110 (common server IPs)
✓ 192.168.1.2-20 (low range)
✓ 192.168.1.50-60 (mid range)
✓ 192.168.1.200-210 (high range)
✓ 192.168.1.254 (gateway)

Returns first successful connection!
```

## ✅ What You'll See

### Backend Console (when starting server):
```
╔════════════════════════════════════════════════════════════════╗
║                                                                ║
║        🏥  UPCHAR SATHI API SERVER RUNNING                    ║
║                                                                ║
║        Environment: development                                ║
║        Port: 5000                                             ║
║        Binding: 0.0.0.0 (all interfaces)                      ║
║                                                                ║
║        📡 Server accessible at:                                ║
║           • Local:    http://localhost:5000                   ║
║           • Network:  http://192.168.1.103:5000               ║
║                                                                ║
║        💡 Flutter App will auto-detect network address         ║
║                                                                ║
╚════════════════════════════════════════════════════════════════╝
```

### Flutter App Console (when starting):
```
╔════════════════════════════════════════════════════════════════╗
║  🔍 DETECTING BACKEND SERVER                                   ║
╚════════════════════════════════════════════════════════════════╝

[Env] Static IP from .env: http://192.168.0.103:5000/api
[NetworkService] 🔍 Detecting backend server...
[NetworkService] ⚡ Testing static IP: 192.168.0.103
[NetworkService] ⚠️  Static IP failed, scanning network...
[NetworkService] 🌐 Starting network scan...
[NetworkService] 📱 Device IP: 192.168.1.105
[NetworkService] 🔍 Scanning subnet: 192.168.1.x on port 5000
[NetworkService] Testing 65 IP addresses...
[NetworkService] ✅ Backend found at: 192.168.1.103:5000

╔════════════════════════════════════════════════════════════════╗
║  ✅ BACKEND CONFIGURED                                         ║
║  📡 URL: http://192.168.1.103:5000                            ║
╚════════════════════════════════════════════════════════════════╝

📱 Device Info:
   WiFi IP: 192.168.1.105
   Network: MyHomeWiFi
   Backend: http://192.168.1.103:5000
```

## 🚀 Quick Start

### Option 1: Fully Automatic (Recommended)
```bash
# 1. Start backend
cd backend
npm start

# 2. Run Flutter app (on physical device)
cd flutter_application_1
flutter run

# That's it! The app finds the backend automatically.
```

### Option 2: With Static IP Fallback
```bash
# 1. Run connectivity test
cd backend
node test-connectivity.js

# This shows your laptop's IP address

# 2. (Optional) Update .env with your laptop's IP
# Edit: flutter_application_1/assets/.env
# Set: BACKEND_API_URL=http://192.168.x.x:5000/api

# 3. Start backend
npm start

# 4. Run Flutter app
cd flutter_application_1
flutter run
```

## 🔧 Troubleshooting

### Issue 1: "Not connected to WiFi"
**Symptoms:**
```
[NetworkService] ❌ Not connected to WiFi
```

**Solution:**
- Phone must be connected to WiFi (not mobile data)
- Grant location permission (required for WiFi info on Android)
- Check `AndroidManifest.xml` has these permissions:
  ```xml
  <uses-permission android:name="android.permission.ACCESS_WIFI_STATE" />
  <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
  <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
  ```

### Issue 2: "No backend found on subnet"
**Symptoms:**
```
[NetworkService] ❌ No backend found on subnet 192.168.1.x
[NetworkService] ⚠️  Using emulator localhost (no backend detected)
```

**Possible Causes:**

1. **Backend not running**
   ```bash
   # Solution: Start the backend
   cd backend
   npm start
   ```

2. **Different WiFi networks**
   ```
   Laptop: 192.168.0.103  (WiFi Network A)
   Phone:  192.168.1.105  (WiFi Network B)
   
   Solution: Connect both to SAME WiFi network
   ```

3. **Firewall blocking port 5000**
   ```bash
   # Windows: Allow port 5000
   netsh advfirewall firewall add rule name="Node Backend" dir=in action=allow protocol=TCP localport=5000
   
   # macOS: Allow in System Preferences > Security > Firewall
   
   # Linux:
   sudo ufw allow 5000/tcp
   ```

4. **Backend bound to localhost only**
   ```javascript
   // ❌ Wrong:
   app.listen(5000, 'localhost')
   
   // ✅ Correct (already configured):
   app.listen(5000, '0.0.0.0')
   ```

### Issue 3: Connection timeout / Network error
**Symptoms:**
```
Network error: Connection timeout
```

**Solution:**

1. **Test backend is accessible:**
   ```bash
   # From laptop:
   curl http://localhost:5000
   
   # From phone (Chrome browser):
   # Open: http://192.168.x.x:5000
   # (use laptop's IP shown in backend console)
   ```

2. **Check Flutter is using correct URL:**
   - Look for `Backend: http://...` in Flutter console
   - Should match laptop's network IP from backend console

3. **Refresh network detection:**
   ```dart
   // In code, call this when WiFi changes:
   await Env.refreshBackendUrl();
   ```

### Issue 4: Static IP in .env is outdated
**Symptoms:**
```
[NetworkService] ⚡ Testing static IP: 192.168.0.103
[NetworkService] ⚠️  Static IP failed, scanning network...
```

**This is NORMAL!** The app falls back to network scanning automatically.

**To update (optional):**
```bash
# 1. Run diagnostic
cd backend
node test-connectivity.js

# 2. Copy the recommended IP

# 3. Edit: flutter_application_1/assets/.env
BACKEND_API_URL=http://NEW_IP:5000/api
```

### Issue 5: Detection is slow (>5 seconds)
**Cause:** Network scanning 65+ IP addresses

**Solutions:**

1. **Add static IP to .env** (tested first)
   ```
   BACKEND_API_URL=http://192.168.1.103:5000/api
   ```
   If static IP works, detection takes only 1 second!

2. **Reduce scan range** (edit `network_service.dart`):
   ```dart
   // Only scan common IPs
   final priorityIPs = <String>[
     '$subnet.1',
     for (int i = 100; i <= 105; i++) '$subnet.$i',
   ];
   ```

## 📋 Checklist

Before running the app:

- [ ] Backend server is running (`npm start`)
- [ ] Backend shows "Server accessible at: http://192.168.x.x:5000"
- [ ] Phone connected to WiFi (not mobile data)
- [ ] Phone and laptop on SAME WiFi network
- [ ] Firewall allows port 5000
- [ ] App has WiFi permissions (AndroidManifest.xml)

## 🔍 Diagnostic Tools

### 1. Network Connectivity Test
```bash
cd backend
node test-connectivity.js
```
Shows:
- All network interfaces
- Port 5000 status (in use / available)
- Recommended IP for .env file

### 2. Manual IP Verification
```bash
# Windows: Find laptop IP
ipconfig

# macOS/Linux: Find laptop IP
ifconfig

# Look for "IPv4 Address" or "inet" (not 127.0.0.1)
```

### 3. Test Backend from Phone
1. Open Chrome on phone
2. Navigate to: `http://LAPTOP_IP:5000`
3. Should see server response

## 💡 Best Practices

### For Development:
1. **Keep backend running** while developing
2. **Check console logs** for detection messages
3. **Use physical device** (emulator can't scan network)

### For Production:
1. Deploy backend to cloud (Render, Heroku, etc.)
2. Update .env with production URL:
   ```
   BACKEND_API_URL=https://your-app.onrender.com/api
   ```
3. App will use production URL directly (no scanning needed)

## 📞 Support

If detection still fails after following this guide:

1. Run: `node backend/test-connectivity.js`
2. Check Flutter console output
3. Verify both devices are on same WiFi
4. Check firewall settings
5. Try static IP in .env as fallback

## 🎯 Summary

✅ **Automatic detection works across WiFi changes**
✅ **No manual IP updates needed**
✅ **Falls back to static IP if provided**
✅ **Comprehensive error logging**
✅ **Works for development and production**

The app is now **network-portable** - it adapts to your environment automatically!
