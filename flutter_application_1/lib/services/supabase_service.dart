import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/env.dart';

/// Singleton wrapper around the Supabase client.
///
/// Initialise once in main():
///   await SupabaseService.initialize();
///
/// Then access the client anywhere:
///   SupabaseService.client
///   SupabaseService.db      // shorthand for .client.from(...)
class SupabaseService {
  SupabaseService._();

  // ─── Initialisation ──────────────────────────────────────────────────────
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      anonKey: Env.supabaseAnonKey,
      // Optional: enable realtime on all tables via Broadcast/Presence
      // realtimeClientOptions: const RealtimeClientOptions(eventsPerSecond: 2),
    );
  }

  // ─── Accessors ────────────────────────────────────────────────────────────
  static SupabaseClient get client => Supabase.instance.client;

  /// Shorthand: SupabaseService.db.from('table').select()
  static SupabaseQueryBuilder db(String table) => client.from(table);

  /// Current authenticated user (null if not signed in)
  static User? get currentUser => client.auth.currentUser;

  static Stream<AuthState> get authStateChanges =>
      client.auth.onAuthStateChange;

  // ─── Auth helpers ─────────────────────────────────────────────────────────

  /// Sign up with email + password.
  /// Optionally pass [data] map for user_metadata (e.g. role, display_name).
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    return client.auth.signUp(email: email, password: password, data: data);
  }

  /// Sign in with email + password.
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return client.auth.signInWithPassword(email: email, password: password);
  }

  /// Sign out.
  static Future<void> signOut() async => client.auth.signOut();

  // ─── Database helpers ──────────────────────────────────────────────────────

  /// Insert a row and return the inserted record.
  static Future<List<Map<String, dynamic>>> insert(
    String table,
    Map<String, dynamic> values,
  ) async {
    return await client.from(table).insert(values).select();
  }

  /// Upsert (insert or update) a row.
  static Future<List<Map<String, dynamic>>> upsert(
    String table,
    Map<String, dynamic> values, {
    String conflictTarget = 'id',
  }) async {
    return await client
        .from(table)
        .upsert(values, onConflict: conflictTarget)
        .select();
  }

  /// Select rows matching [filters] (a map of column → value).
  /// Example: select('profiles', filters: {'role': 'doctor'})
  static Future<List<Map<String, dynamic>>> select(
    String table, {
    Map<String, dynamic>? filters,
    String columns = '*',
    int? limit,
  }) async {
    var filterQuery = client.from(table).select(columns);
    if (filters != null) {
      for (final entry in filters.entries) {
        filterQuery = filterQuery.eq(entry.key, entry.value);
      }
    }
    if (limit != null) {
      return await filterQuery.limit(limit);
    }
    return await filterQuery;
  }

  /// Update rows where [column] equals [value].
  static Future<List<Map<String, dynamic>>> update(
    String table,
    Map<String, dynamic> values, {
    required String column,
    required Object value,
  }) async {
    return await client.from(table).update(values).eq(column, value).select();
  }

  /// Delete rows where [column] equals [value].
  static Future<void> delete(
    String table, {
    required String column,
    required Object value,
  }) async {
    await client.from(table).delete().eq(column, value);
  }

  // ─── Storage helpers ───────────────────────────────────────────────────────

  /// Upload bytes to [bucket]/[path] and return the public URL.
  static Future<String> uploadFile({
    required String bucket,
    required String path,
    required List<int> bytes,
    String contentType = 'application/octet-stream',
  }) async {
    await client.storage
        .from(bucket)
        .uploadBinary(
          path,
          Uint8List.fromList(bytes),
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );
    return client.storage.from(bucket).getPublicUrl(path);
  }

  /// Get the public URL of an existing file.
  static String publicUrl(String bucket, String path) =>
      client.storage.from(bucket).getPublicUrl(path);
}
