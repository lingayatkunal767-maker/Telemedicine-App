// ─── Local DB Service ─────────────────────────────────────────────────────────
// SQLite database for medicines catalogue and call history.
// Uses `sqflite` package.

import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;


class CallRecord {
  final int? id;
  final String date;
  final int durationSecs;
  final String summary;
  final String language;

  /// Full conversation: list of {'role': 'user'|'assistant', 'text': '...', 'time': '...'}
  final List<Map<String, String>> conversationLog;

  const CallRecord({
    this.id,
    required this.date,
    required this.durationSecs,
    required this.summary,
    required this.language,
    this.conversationLog = const [],
  });

  Map<String, dynamic> toMap() => {
    'date': date,
    'duration_secs': durationSecs,
    'summary': summary,
    'language': language,
    'conversation_log': jsonEncode(conversationLog),
  };

  factory CallRecord.fromMap(Map<String, dynamic> m) => CallRecord(
    id: m['id'] as int?,
    date: m['date'] as String,
    durationSecs: m['duration_secs'] as int,
    summary: m['summary'] as String,
    language: m['language'] as String? ?? 'hi-IN',
    conversationLog: (() {
      try {
        final raw = m['conversation_log'] as String? ?? '[]';
        final list = jsonDecode(raw) as List<dynamic>;
        return list.map((e) => Map<String, String>.from(e as Map)).toList();
      } catch (_) {
        return <Map<String, String>>[];
      }
    })(),
  );
}

// ── Appointment record ──────────────────────────────────────────────────────
class AppointmentRecord {
  final int? id;
  final String doctorName;
  final String specialty;
  final String date; // e.g. "7 January 2026"
  final String timeSlot; // e.g. "9:00 - 12:00"
  final String patientName;
  final String patientAge;
  final String gender;
  final String problem;
  final String status; // "Pending" | "Confirmed"
  final String createdAt;

  const AppointmentRecord({
    this.id,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.timeSlot,
    required this.patientName,
    required this.patientAge,
    required this.gender,
    required this.problem,
    this.status = 'Pending',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'doctor_name': doctorName,
    'specialty': specialty,
    'date': date,
    'time_slot': timeSlot,
    'patient_name': patientName,
    'patient_age': patientAge,
    'gender': gender,
    'problem': problem,
    'status': status,
    'created_at': createdAt,
  };

  factory AppointmentRecord.fromMap(Map<String, dynamic> m) =>
      AppointmentRecord(
        id: m['id'] as int?,
        doctorName: m['doctor_name'] as String,
        specialty: m['specialty'] as String? ?? '',
        date: m['date'] as String,
        timeSlot: m['time_slot'] as String,
        patientName: m['patient_name'] as String,
        patientAge: m['patient_age'] as String? ?? '',
        gender: m['gender'] as String? ?? '',
        problem: m['problem'] as String? ?? '',
        status: m['status'] as String? ?? 'Pending',
        createdAt: m['created_at'] as String,
      );
}

// ── Health record ───────────────────────────────────────────────────────────
class HealthRecord {
  final int? id;
  final String doctorName;
  final String date;
  final String diagnosis;
  final String prescription;
  final String patientName;
  final String createdAt;

  const HealthRecord({
    this.id,
    required this.doctorName,
    required this.date,
    required this.diagnosis,
    required this.prescription,
    required this.patientName,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'doctor_name': doctorName,
    'date': date,
    'diagnosis': diagnosis,
    'prescription': prescription,
    'patient_name': patientName,
    'created_at': createdAt,
  };

  factory HealthRecord.fromMap(Map<String, dynamic> m) => HealthRecord(
    id: m['id'] as int?,
    doctorName: m['doctor_name'] as String,
    date: m['date'] as String,
    diagnosis: m['diagnosis'] as String,
    prescription: m['prescription'] as String,
    patientName: m['patient_name'] as String,
    createdAt: m['created_at'] as String,
  );
}

// ── Doctor Schedule record ──────────────────────────────────────────────────
class DoctorSchedule {
  final int? id;
  final String doctorName;
  final String specialty;
  final String date;
  final String timeSlot;
  final String clinicInfo;
  final String city;

  const DoctorSchedule({
    this.id,
    required this.doctorName,
    required this.specialty,
    required this.date,
    required this.timeSlot,
    required this.clinicInfo,
    required this.city,
  });

  Map<String, dynamic> toMap() => {
    'doctor_name': doctorName,
    'specialty': specialty,
    'date': date,
    'time_slot': timeSlot,
    'clinic_info': clinicInfo,
    'city': city,
  };

  factory DoctorSchedule.fromMap(Map<String, dynamic> m) => DoctorSchedule(
    id: m['id'] as int?,
    doctorName: m['doctor_name'] as String,
    specialty: m['specialty'] as String,
    date: m['date'] as String,
    timeSlot: m['time_slot'] as String,
    clinicInfo: m['clinic_info'] as String,
    city: m['city'] as String,
  );
}

class LocalDbService {
  static Database? _db;
  
  // Dummy lists for Web since sqflite is unsupported there
  static final List<CallRecord> _webCallRecords = [];
  static final List<AppointmentRecord> _webAppointments = [
    AppointmentRecord(
      id: 1,
      doctorName: 'Dr. R. D. Sharma',
      specialty: 'General Physician',
      date: 'Today',
      timeSlot: '9:00 - 12:00',
      patientName: 'John Doe',
      patientAge: '30',
      gender: 'Male',
      problem: 'Fever and Cough',
      status: 'Confirmed',
      createdAt: DateTime.now().toIso8601String(),
    )
  ];
  static final List<HealthRecord> _webHealthRecords = [];
  static final List<DoctorSchedule> _webDoctorSchedules = [];

  static Future<Database> get database async {
    if (kIsWeb) {
      throw Exception('SQLite is not supported on web. Do not await `database`.');
    }
    _db ??= await _initDb();
    return _db!;
  }

  static Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'upchar_sathi.db');

    return openDatabase(
      path,
      version: 6,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE call_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date TEXT NOT NULL,
            duration_secs INTEGER NOT NULL,
            summary TEXT,
            language TEXT,
            conversation_log TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE appointments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            doctor_name TEXT NOT NULL,
            specialty TEXT,
            date TEXT NOT NULL,
            time_slot TEXT NOT NULL,
            patient_name TEXT NOT NULL,
            patient_age TEXT,
            gender TEXT,
            problem TEXT,
            status TEXT DEFAULT 'Pending',
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE health_records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            doctor_name TEXT NOT NULL,
            date TEXT NOT NULL,
            diagnosis TEXT NOT NULL,
            prescription TEXT NOT NULL,
            patient_name TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE doctor_schedules (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            doctor_name TEXT NOT NULL,
            specialty TEXT NOT NULL,
            date TEXT NOT NULL,
            time_slot TEXT NOT NULL,
            clinic_info TEXT NOT NULL,
            city TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          try {
            await db.execute(
              'ALTER TABLE call_history ADD COLUMN conversation_log TEXT',
            );
          } catch (_) {}
        }
        if (oldVersion < 4) {
          try {
            await db.execute('''
              CREATE TABLE IF NOT EXISTS appointments (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                doctor_name TEXT NOT NULL,
                specialty TEXT,
                date TEXT NOT NULL,
                time_slot TEXT NOT NULL,
                patient_name TEXT NOT NULL,
                patient_age TEXT,
                gender TEXT,
                problem TEXT,
                status TEXT DEFAULT 'Pending',
                created_at TEXT NOT NULL
              )
            ''');
          } catch (_) {}
        }
        if (oldVersion < 5) {
          try {
            await db.execute('''
              CREATE TABLE IF NOT EXISTS health_records (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                doctor_name TEXT NOT NULL,
                date TEXT NOT NULL,
                diagnosis TEXT NOT NULL,
                prescription TEXT NOT NULL,
                patient_name TEXT NOT NULL,
                created_at TEXT NOT NULL
              )
            ''');
          } catch (_) {}
        }
        if (oldVersion < 6) {
          try {
            await db.execute('''
              CREATE TABLE IF NOT EXISTS doctor_schedules (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                doctor_name TEXT NOT NULL,
                specialty TEXT NOT NULL,
                date TEXT NOT NULL,
                time_slot TEXT NOT NULL,
                clinic_info TEXT NOT NULL,
                city TEXT NOT NULL
              )
            ''');
          } catch (_) {}
        }
      },
    );
  }

  // ── Queries ──────────────────────────────────────────────────────────────────

  /// Saves a completed call record.
  static Future<int> saveCallRecord(CallRecord record) async {
    if (kIsWeb) {
      _webCallRecords.insert(0, record);
      return _webCallRecords.length;
    }
    final db = await database;
    return db.insert('call_history', record.toMap());
  }

  /// Returns recent call history (latest first).
  static Future<List<CallRecord>> getCallHistory({int limit = 20}) async {
    if (kIsWeb) {
      return _webCallRecords.take(limit).toList();
    }
    final db = await database;
    final rows = await db.query(
      'call_history',
      orderBy: 'id DESC',
      limit: limit,
    );
    return rows.map(CallRecord.fromMap).toList();
  }

  /// Saves a booked appointment.
  static Future<int> saveAppointment(AppointmentRecord record) async {
    if (kIsWeb) {
      _webAppointments.insert(0, record);
      return _webAppointments.length;
    }
    final db = await database;
    return db.insert('appointments', record.toMap());
  }

  /// Returns all appointments (latest first).
  static Future<List<AppointmentRecord>> getAppointments({
    int limit = 50,
  }) async {
    if (kIsWeb) {
      return _webAppointments.take(limit).toList();
    }
    final db = await database;
    final rows = await db.query(
      'appointments',
      orderBy: 'id DESC',
      limit: limit,
    );
    return rows.map(AppointmentRecord.fromMap).toList();
  }

  /// Updates an existing appointment.
  static Future<int> updateAppointment(AppointmentRecord record) async {
    if (kIsWeb) {
      final index = _webAppointments.indexWhere((r) => r.id == record.id);
      if (index != -1) {
        _webAppointments[index] = record;
        return 1;
      }
      return 0;
    }
    final db = await database;
    return db.update(
      'appointments',
      record.toMap(),
      where: 'id = ?',
      whereArgs: [record.id],
    );
  }

  /// Saves a health record.
  static Future<int> saveHealthRecord(HealthRecord record) async {
    if (kIsWeb) {
      _webHealthRecords.insert(0, record);
      return _webHealthRecords.length;
    }
    final db = await database;
    return db.insert('health_records', record.toMap());
  }

  /// Returns all health records (latest first).
  static Future<List<HealthRecord>> getHealthRecords({
    int limit = 50,
  }) async {
    if (kIsWeb) {
      return _webHealthRecords.take(limit).toList();
    }
    final db = await database;
    final rows = await db.query(
      'health_records',
      orderBy: 'id DESC',
      limit: limit,
    );
    return rows.map(HealthRecord.fromMap).toList();
  }

  /// Saves a doctor schedule record.
  static Future<int> saveDoctorSchedule(DoctorSchedule record) async {
    if (kIsWeb) {
      _webDoctorSchedules.insert(0, record);
      return _webDoctorSchedules.length;
    }
    final db = await database;
    return db.insert('doctor_schedules', record.toMap());
  }

  /// Returns all doctor schedules (latest first).
  static Future<List<DoctorSchedule>> getDoctorSchedules({
    int limit = 50,
  }) async {
    if (kIsWeb) {
      return _webDoctorSchedules.take(limit).toList();
    }
    final db = await database;
    final rows = await db.query(
      'doctor_schedules',
      orderBy: 'id DESC',
      limit: limit,
    );
    return rows.map(DoctorSchedule.fromMap).toList();
  }

}
