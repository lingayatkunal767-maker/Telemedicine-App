# Upchar Sathi - Backend Setup Guide

## 🚀 Quick Start

### 1. Install Dependencies

```bash
cd backend
npm install
```

### 2. Set up PostgreSQL Database

**Option A: Aiven Cloud PostgreSQL (Recommended for Production)**
- ✅ Free tier available
- ✅ Managed service (no maintenance)
- ✅ SSL enabled by default
- ✅ Automated backups
- ✅ Easy scaling

**📖 [See detailed Aiven setup guide →](AIVEN_SETUP_GUIDE.md)**

**Option B: Local PostgreSQL**
```bash
# Install PostgreSQL
# https://www.postgresql.org/download/

# Create database
createdb upchar_sathi
```

### 3. Configure Environment Variables

```bash
# Copy the example file
copy .env.example .env

# Edit .env file with your database connection
```

**Required environment variables:**
```env
PORT=5000
DATABASE_URL=postgresql://localhost:5432/upchar_sathi?schema=public
JWT_SECRET=your-super-secure-secret-key-min-32-characters
JWT_EXPIRE=7d
SARVAM_API_KEY=your_sarvam_api_key
```

**For Aiven Cloud:**
```env
DATABASE_URL=postgres://avnadmin:password@your-service.aivencloud.com:25060/defaultdb?sslmode=require
```

### 4. Run Database Migrations

```bash
# Generate Prisma Client
npx prisma generate

# Create database tables
npx prisma migrate dev --name init
```

### 5. Start the Server

**Development mode (with auto-reload):**
```bash
npm run dev
```

**Production mode:**
```bash
npm start
```

Server will run on `http://localhost:5000`

### 6. (Optional) Seed Test Data

```bash
# Open Prisma Studio to add test data
npx prisma studio
```

---

## 📁 Project Structure

```
backend/
├── controllers/        # Request handlers (Prisma-based)
│   ├── auth.controller.js
│   ├── doctor.controller.js
│   ├── appointment.controller.js
│   └── medicine.controller.js
├── prisma/            # Database schema and migrations
│   └── schema.prisma  # PostgreSQL schema with all models
├── routes/            # API routes
│   ├── auth.routes.js
│   ├── doctor.routes.js
│   ├── appointment.routes.js
│   ├── medicine.routes.js
│   ├── user.routes.js
│   └── record.routes.js
├── middleware/        # Custom middleware
│   └── auth.middleware.js
├── .env              # Environment variables (create this!)
├── .env.example      # Example environment file
├── server.js         # Entry point (Prisma Client initialized here)
├── package.json      # Dependencies
├── README.md         # This file
└── AIVEN_SETUP_GUIDE.md  # Detailed Aiven PostgreSQL setup guide
```

---

## 🗄️ Database Technology

This backend uses:
- **PostgreSQL** - Relational database for data integrity
- **Prisma ORM** - Modern, type-safe database toolkit
- **Aiven Cloud** - Managed PostgreSQL hosting (recommended)

### Why PostgreSQL over MongoDB?

✅ **ACID Compliance** - Critical for healthcare data integrity  
✅ **Relational Data** - Better for appointments linking patients/doctors  
✅ **Type Safety** - Prisma provides excellent TypeScript-like safety  
✅ **Complex Queries** - Easier to write joins and aggregations  
✅ **Data Consistency** - Foreign keys ensure referential integrity  

---

## 🔌 API Endpoints

### Authentication (`/api/auth`)
- `POST /register` - Register new user
- `POST /login` - Login user
- `GET /me` - Get current user (Protected)
- `PUT /update-profile` - Update profile (Protected)
- `PUT /change-password` - Change password (Protected)

### Doctors (`/api/doctors`)
- `GET /` - Get all verified doctors
- `GET /search?q=cardio` - Search doctors
- `GET /:id` - Get doctor by ID
- `PUT /profile` - Update doctor profile (Protected, Doctor only)
- `GET /my/appointments` - Get doctor's appointments (Protected, Doctor only)

### Appointments (`/api/appointments`)
- `POST /` - Book appointment (Protected)
- `GET /my` - Get my appointments (Protected)
- `GET /:id` - Get appointment details (Protected)
- `PUT /:id/cancel` - Cancel appointment (Protected)

### Medicines (`/api/medicines`)
- `GET /` - Get all medicines
- `GET /search?q=paracetamol` - Search medicines
- `GET /:id` - Get medicine by ID

---

## 🧪 Testing the API

### Using PowerShell (Windows)

**1. Health Check:**
```powershell
Invoke-WebRequest -Uri "http://localhost:5000/health" -Method GET
```

**2. Register a Patient:**
```powershell
$body = @{
    email = "patient@test.com"
    password = "password123"
    fullName = "Test Patient"
    mobile = "9876543210"
    role = "patient"
    gender = "Male"
    language = "English"
} | ConvertTo-Json

Invoke-WebRequest -Uri "http://localhost:5000/api/auth/register" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body
```

**3. Login:**
```powershell
$body = @{
    email = "patient@test.com"
    password = "password123"
} | ConvertTo-Json

$response = Invoke-WebRequest -Uri "http://localhost:5000/api/auth/login" `
    -Method POST `
    -ContentType "application/json" `
    -Body $body

$result = $response.Content | ConvertFrom-Json
$token = $result.token
Write-Host "Token: $token"
```

**4. Get Current User (Protected Route):**
```powershell
Invoke-WebRequest -Uri "http://localhost:5000/api/auth/me" `
    -Method GET `
    -Headers @{ "Authorization" = "Bearer $token" }
```

---

## 📱 Connecting Flutter App

Update your Flutter app's API service:

**`lib/services/api_service.dart`:**
```dart
class ApiService {
  static const String baseUrl = 'http://10.0.2.2:5000/api'; // Android Emulator
  // static const String baseUrl = 'http://localhost:5000/api'; // iOS Simulator
  // static const String baseUrl = 'http://192.168.1.100:5000/api'; // Physical device
  
  static String? _token;
  
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };
  
  static void setToken(String token) {
    _token = token;
  }
  
  static Future<http.Response> get(String endpoint) async {
    return await http.get(
      Uri.parse('$baseUrl/$endpoint'),
      headers: headers,
    );
  }
  
  static Future<http.Response> post(String endpoint, Map<String, dynamic> body) async {
    return await http.post(
      Uri.parse('$baseUrl/$endpoint'),
      headers: headers,
      body: jsonEncode(body),
    );
  }
}
```

---

## 🔧 Common Issues & Solutions

### MongoDB Connection Failed
```
✗ MongoDB Connection Error: connect ECONNREFUSED
```
**Solution:** Make sure MongoDB is running:
```bash
# Windows: Start MongoDB service
net start MongoDB

# Or check if mongod is running
mongod --version
```

### Port Already in Use
```
Error: listen EADDRINUSE: address already in use :::5000
```
**Solution:** Change port in `.env` or kill the process using port 5000

To use your IP address to access from physical device:
```powershell
# Find your IP
ipconfig

# Update Flutter app baseUrl to: http://YOUR_IP:5000/api
```

---

## 🎯 Next Steps

1. ✅ Backend is running
2. 🔜 Seed some test data (doctors, medicines)
3. 🔜 Update Flutter services to connect to backend
4. 🔜 Test appointment booking flow
5. 🔜 Add payment integration
6. 🔜 Implement video call feature

---

## 📞 API Response Format

All API responses follow this format:

**Success:**
```json
{
  "success": true,
  "message": "Operation successful",
  "data": { ... }
}
```

**Error:**
```json
{
  "success": false,
  "message": "Error description",
  "error": "Detailed error message"
}
```

---

## 🛡️ Security Features

- ✅ Password hashing with bcrypt
- ✅ JWT authentication
- ✅ Rate limiting
- ✅ CORS protection
- ✅ Helmet security headers
- ✅ Input validation
- ✅ Role-based access control

---

For more help, check the code comments in each file!
