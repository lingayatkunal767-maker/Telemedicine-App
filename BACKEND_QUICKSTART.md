# 🚀 UPCHAR SATHI - QUICK START GUIDE

## ✅ What We've Built

### 1. **Complete Node.js Backend** ✅
- Express.js server with MongoDB
- JWT authentication
- Role-based access control (Patient, Doctor, Pharmacist)
- RESTful API endpoints

### 2. **Database Models** ✅
- User (authentication & profile)
- Doctor (professional details & verification)
- Appointment (booking system)
- Medicine (inventory management)

### 3. **API Endpoints** ✅
- **Authentication:** Register, Login, Profile management
- **Doctors:** List, search, profile management
- **Appointments:** Book, view, cancel
- **Medicines:** List, search

### 4. **Flutter Integration** ✅
- Complete API service with all methods
- Token management
- Error handling

---

## 🎯 START THE BACKEND NOW!

### Step 1: Install MongoDB (if not already installed)

**Option A: Download MongoDB Community**
https://www.mongodb.com/try/download/community

**Option B: Use MongoDB Atlas (Cloud - Easier)**
1. Go to https://www.mongodb.com/cloud/atlas
2. Create free account
3. Create cluster (M0 Free tier)
4. Get connection string
5. Update in `backend/.env`

### Step 2: Install Backend Dependencies

```powershell
cd "C:\Users\Admin\Desktop\New folder\Telemedicine-App-backup\backend"
npm install
```

### Step 3: Start MongoDB (if using local)

```powershell
# In a new terminal
mongod
```

### Step 4: Run Backend Server

**Development mode (with auto-reload):**
```powershell
npm run dev
```

**OR Production mode:**
```powershell
npm start
```

You should see:
```
╔════════════════════════════════════════════════════════════════╗
║        🏥  UPCHAR SATHI API SERVER RUNNING                    ║
║        Port: 5000                                              ║
╚════════════════════════════════════════════════════════════════╝
✓ MongoDB Connected
```

---

## 🧪 TEST THE API

### Test 1: Health Check
```powershell
Invoke-WebRequest -Uri "http://localhost:5000/health"
```

### Test 2: Register a Patient
```powershell
$body = @{
    email = "patient@test.com"
    password = "password123"
    fullName = "Test Patient"
    mobile = "9876543210"
    role = "patient"
    gender = "Male"
    language = "Hindi"
} | ConvertTo-Json

Invoke-WebRequest -Uri "http://localhost:5000/api/auth/register" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body
```

### Test 3: Login
```powershell
$body = @{
    email = "patient@test.com"
    password = "password123"
} | ConvertTo-Json

$response = Invoke-WebRequest -Uri "http://localhost:5000/api/auth/login" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body

# Extract token
$result = $response.Content | ConvertFrom-Json
$token = $result.token
Write-Host "✓ Login successful! Token: $token"
```

---

## 📱 CONNECT FLUTTER APP TO BACKEND

### Step 1: Update API Base URL

Edit `flutter_application_1/lib/services/api_service.dart`:

**For Android Emulator:**
```dart
static const String baseUrl = 'http://10.0.2.2:5000/api';
```

**For Physical Device:**
```dart
// Find your computer's IP address
// Windows: ipconfig
// Use: http://YOUR_IP:5000/api
static const String baseUrl = 'http://192.168.1.100:5000/api';
```

### Step 2: Replace Login Logic

Update `lib/screens/login_screen.dart` to use the new API:

```dart
import '../services/api_service.dart';

// In your login method:
try {
  final result = await ApiService.login(
    email: email,
    password: password,
  );
  
  // Navigate to home
  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => PatientHomeScreen(),
    ),
  );
} on ApiException catch (e) {
  // Show error
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(e.message)),
  );
}
```

### Step 3: Load Doctors Dynamically

```dart
import '../services/api_service.dart';

// In your doctor list screen:
Future<void> _loadDoctors() async {
  try {
    final result = await ApiService.getDoctors(
      specialization: 'General Physician',
      page: 1,
      limit: 10,
    );
    
    setState(() {
      doctors = result['doctors'];
    });
  } on ApiException catch (e) {
    print('Error: ${e.message}');
  }
}
```

---

## 📊 BACKEND STRUCTURE

```
backend/
├── controllers/          # Business logic
│   ├── auth.controller.js
│   ├── doctor.controller.js
│   ├── appointment.controller.js
│   └── medicine.controller.js
│
├── models/              # Database schemas
│   ├── User.model.js
│   ├── Doctor.model.js
│   ├── Appointment.model.js
│   └── Medicine.model.js
│
├── routes/              # API routes
│   ├── auth.routes.js
│   ├── doctor.routes.js
│   ├── appointment.routes.js
│   └── medicine.routes.js
│
├── middleware/          # Authentication & authorization
│   └── auth.middleware.js
│
├── server.js            # Entry point
├── package.json         # Dependencies
└── .env                 # Configuration
```

---

## 🔐 AUTHENTICATION FLOW

1. **User registers** → Backend creates account → Returns JWT token
2. **User logs in** → Backend validates → Returns JWT token
3. **Flutter saves token** → `ApiService.setToken(token)`
4. **All API calls** → Include token in Authorization header
5. **Backend verifies token** → Allows/denies access

---

## 🎯 NEXT STEPS

### 1. **Seed Sample Data** (Optional but recommended)
Create some test doctors and medicines to see in your app.

### 2. **Update Flutter Screens**
Replace static data with API calls:
- Login Screen ✅
- Doctor List → `ApiService.getDoctors()`
- Appointment Booking → `ApiService.bookAppointment()`
- Medicine Search → `ApiService.searchMedicines()`

### 3. **Test End-to-End**
1. Start backend server
2. Run Flutter app
3. Register/Login
4. Browse doctors
5. Book appointment
6. Check appointment list

---

## 🆘 TROUBLESHOOTING

### Backend won't start
```
✗ MongoDB Connection Error
```
**Fix:** Make sure MongoDB is running (`mongod` command)

### Flutter can't connect
```
SocketException: Failed host lookup
```
**Fix:** Check baseUrl in `api_service.dart`:
- Emulator: Use `10.0.2.2`
- Physical device: Use your computer's IP address

### "Not authorized" error
```
Not authorized - No token provided
```
**Fix:** Make sure you're logged in and token is saved

---

## 📞 API ENDPOINTS REFERENCE

### Auth
- `POST /api/auth/register` - Register
- `POST /api/auth/login` - Login
- `GET /api/auth/me` - Get current user (Protected)
- `PUT /api/auth/update-profile` - Update profile (Protected)

### Doctors
- `GET /api/doctors` - Get all doctors
- `GET /api/doctors/search?q=cardio` - Search
- `GET /api/doctors/:id` - Get doctor details

### Appointments
- `POST /api/appointments` - Book appointment (Protected)
- `GET /api/appointments/my` - My appointments (Protected)
- `PUT /api/appointments/:id/cancel` - Cancel (Protected)

### Medicines
- `GET /api/medicines` - Get medicines
- `GET /api/medicines/search?q=aspirin` - Search

---

## ✨ YOU'RE READY TO GO!

Your backend is production-ready with:
✅ Secure authentication
✅ Role-based access
✅ Complete CRUD operations
✅ Error handling
✅ Input validation
✅ Rate limiting
✅ CORS protection

**Now run the backend and start testing!** 🚀
