# Upchar Sathi — AI Health Call Feature Setup Guide

## 🎯 What This Feature Does
Patients tap **"Call Service"** and are connected to **Aarogya Mitra** — an AI health assistant that:
- Understands **11 Indian languages** (Hindi, Bengali, Tamil, Telugu, Marathi, Gujarati, Kannada, Malayalam, Odia, Punjabi, English)
- Converts your voice → text (Sarvam STT)
- Consults a health AI (`sarvam-m` LLM) and replies with medical guidance
- Speaks the response back in your language (Sarvam TTS `bulbul:v3`)
- Shows medicine suggestions from a local database after the call

---

## 🔑 Step 1: Get Your Sarvam AI API Key

1. Go to **[https://dashboard.sarvam.ai](https://dashboard.sarvam.ai)**
2. Sign up / Log in with your email
3. Navigate to **API Keys** → **Create New Key**
4. Copy your key (starts with `sk-...`)

---

## ⚙️ Step 2: Configure the API Key

Open this file and paste your key:

```
lib/services/sarvam_service.dart
```

Find and replace line:
```dart
defaultValue: 'YOUR_SARVAM_API_KEY_HERE',
```

**Option A — Direct (for testing only, never commit!):**
```dart
defaultValue: 'sk-your-actual-key-here',
```

**Option B — Recommended (via `--dart-define`):**
```bash
flutter run --dart-define=SARVAM_KEY=sk-your-actual-key-here
```

---

## 📦 Step 3: Install Dependencies

```bash
cd "d:\Telemedicine App\flutter_application_1"
flutter pub get
```

---

## 🤖 Step 4: Android Permissions

Add these to `android/app/src/main/AndroidManifest.xml` **before** `<application>`:

```xml
<uses-permission android:name="android.permission.RECORD_AUDIO" />
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
```

Also set `minSdkVersion` to **21** in `android/app/build.gradle`:
```gradle
minSdkVersion 21
```

---

## 🚀 Step 5: Run the App

```bash
flutter run
```

Or for release APK:
```bash
flutter build apk --dart-define=SARVAM_KEY=sk-your-key-here --release
```

---

## 🗺️ How to Test the Feature

1. Launch app → select **Hindi** language → Login as Patient
2. On Patient Home screen → tap **"Call Service"** tile
3. You'll see the **AI Call Screen** with Aarogya Mitra
4. Wait for the **ringing animation** (~3 sec) → call connects
5. Select your language (top dropdown) — default is Hindi
6. **Press & hold** the green 🎙️ mic button
7. Speak your symptom e.g. *"Mujhe bukhar hai aur sir dard hai"*
8. Release the button — AI will transcribe, think, and speak back
9. Continue the conversation (3-4 back-and-forths)
10. Say *"Dhanyavad"* (thank you) — AI will generate a summary
11. Tap 🔴 **End Call** button → see medicine suggestions

---

## 🌐 Supported Languages

| Language | Code | Voice Speaker |
|----------|------|--------------|
| Hindi | hi-IN | anand |
| English | en-IN | anand |
| Bengali | bn-IN | anand |
| Gujarati | gu-IN | anand |
| Kannada | kn-IN | anand |
| Malayalam | ml-IN | anand |
| Marathi | mr-IN | anand |
| Odia | od-IN | anand |
| Punjabi | pa-IN | anand |
| Tamil | ta-IN | anand |
| Telugu | te-IN | anand |

---

## 🗄️ Local Database (Medicines)

The app auto-creates a SQLite database (`upchar_sathi.db`) on first run with **20 pre-seeded medicines**:

| Medicine | Hindi Name | Use Case |
|---------|------------|---------|
| Paracetamol | पेरासिटामोल | Fever, headache |
| ORS | ओआरएस | Diarrhoea, dehydration |
| Cetirizine | सेटिरिज़ीन | Allergy, cold |
| Ibuprofen | इबुप्रोफेन | Pain, inflammation |
| Antacid | एंटासिड | Acidity, gas |
| Metronidazole | मेट्रोनिडाज़ोल | Stomach infection |
| Cough Syrup | खांसी की दवाई | Cough |
| Zinc | जिंक | Child diarrhoea |
| Iron + Folic Acid | आयरन एवं फोलिक एसिड | Anaemia |
| Metformin | मेटफॉर्मिन | Diabetes |
| ... and 10 more | | |

---

## ❗ Troubleshooting

| Issue | Fix |
|-------|-----|
| `403 Forbidden` from Sarvam API | API key invalid or expired — regenerate |
| Mic not working | Grant microphone permission in device settings |
| No audio playback | Check device volume; `just_audio` needs audio focus |
| `minSdkVersion` error | Set `minSdkVersion 21` in `android/app/build.gradle` |
| STT returns empty | Speak louder, or check network connection |
| `sqflite` crash | Run `flutter clean && flutter pub get` |

---

## 🏗️ Architecture Overview

```
Patient taps "Call Service"
        ↓
  AICallScreen (ringing animation)
        ↓
  Connected state — mic button appears
        ↓
  Patient holds mic → AudioRecorder captures WAV
        ↓
  SarvamService.transcribeAudio() → STT → text
        ↓
  SarvamService.chat() → sarvam-m LLM → response text
        ↓
  SarvamService.textToSpeech() → bulbul:v3 → WAV bytes
        ↓
  AudioPlayer plays WAV → patient hears AI response
        ↓ (repeat 2-5 times)
  Patient ends call
        ↓
  LocalDbService.getMedicinesForSymptoms() → 5 medicines
        ↓
  CallSummaryScreen shows summary + medicine cards
```

---

## ✨ Recently Implemented Features (Updates)

### 👨‍⚕️ Doctor Side:
1. **Patient Records Management:** Doctors can navigate to the **"Patient Records"** screen from their dashboard. Here, they can view patient history and actively create new records (Patient Problem, Prescription) immediately after consultations.
2. **Schedule Management:** Doctors can publish their availability (date, time slot, specialty, clinic info) directly to the system.
3. **Reschedule Appointments:** Doctors can tap the **"Reschedule Appt."** card to view upcoming appointments and seamlessly change the date and time. This directly modifies the existing appointment record to prevent duplicates.

### 🤒 Patient Side:
1. **Dynamic Appointment Booking:** The Patient's **"Book Appointment"** screen dynamically fetches the actual schedules published by the doctors rather than using hard-coded defaults.
2. **Live Reschedule Notifications:** When a doctor reschedules an appointment, the Patient Home Screen instantly surfaces a high-visibility alert box (in orange) indicating the new date and time for their consultation.

---

## 📝 Notes for Production

- Move API key to **server-side proxy** — never ship raw API keys in APK
- Add **rate limiting** — Sarvam has quota limits per subscription
- For villages with **poor internet**: cache common AI responses locally
- Add **offline mode**: show cached medicines if no network
- Sarvam STT works best with **clear speech** and **minimal background noise**
