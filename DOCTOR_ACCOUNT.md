# Sample Doctor Account - Created Successfully ✓

## Account Details

**Email:** `doctor.sharma@hospital.com`  
**Password:** `Doctor@123`  
**Role:** DOCTOR  
**Full Name:** Dr. Rajesh Sharma  
**Mobile:** 9876543210  
**Gender:** MALE  
**Language:** ENGLISH

## Doctor Profile Details

- **Registration Number:** MCI-2015-12345
- **Medical Council:** Medical Council of India
- **Degree:** MBBS
- **Specialization:** General Physician
- **Experience:** 5-10 Years
- **License Expiry:** December 31, 2030
- **Hospital Name:** City General Hospital
- **Hospital Address:** 123 Main Street, Medical District
- **City:** Mumbai
- **State:** Maharashtra
- **Pincode:** 400001
- **Working Hours:** 09:00 AM - 06:00 PM

## Authentication Token

```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6ImVlOTg2NDkwLWMwNDktNGM0MC05MGQ5LWI1NDlhMzQzZWRmMyIsImlhdCI6MTc3MjU5ODg2MCwiZXhwIjoxNzc1MTkwODYwfQ.RFc4l6U-m8PiVc_o4TwRMhQB4PXDsVM6U2VG60LvKnw
```

## User ID

```
ee986490-c049-4c40-90d9-b549a343edf3
```

## How to Use

### 1. Login to the App

Open your Flutter app and use these credentials:
- Email: `doctor.sharma@hospital.com`
- Password: `Doctor@123`

### 2. Access Doctor Features

Once logged in, you'll have access to:
- Doctor Dashboard
- Video Consultation
- Patient Management
- Appointment Scheduling

### 3. Test Video Calling

As a doctor, you can:
- Start video consultations with patients
- View patient details
- Manage appointments

## Backend Verification

The account was successfully created in the PostgreSQL database via the backend API:
- **Endpoint:** `POST http://10.131.22.21:5000/api/auth/register`
- **Status:** 201 Created
- **Database:** Aiven PostgreSQL
- **Token Expiry:** 30 days

## Additional Test Accounts

### Patient Account
- **Email:** `testuser123@test.com`  
- **Password:** `Pass123456`

You can use both accounts to test doctor-patient video calling functionality.

---

**Created:** March 4, 2026  
**Backend Server:** http://10.131.22.21:5000  
**Authentication:** JWT Token-based (30-day expiry)
