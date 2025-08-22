import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String supabaseUrl = "SUPABASE_URL";
  static const String supabaseAnonKey = "SUPABASE_ANON_KEY";

  static Future<void> initialize() async {
    await Supabase.initialize(
        url: dotenv.get('SUPABASE_URL'), anonKey: dotenv.get('SUPABASE_KEY'));
  }

  static SupabaseClient get client => Supabase.instance.client;
}

class SupabaseAuth {
  static final _supabase = SupabaseConfig.client;

  // Sign up with email and password
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
  }) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
      data: fullName != null ? {'full_name': fullName} : null,
    );
  }

  // Sign in with email and password
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Sign out
  static Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Get current user
  static User? get currentUser => _supabase.auth.currentUser;

  // Get auth state changes stream
  static Stream<AuthState> get authStateChanges =>
      _supabase.auth.onAuthStateChange;

  // Reset password
  static Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }
}

class SupabaseService {
  static final _supabase = SupabaseConfig.client;

  // Generic select operation
  static Future<List<Map<String, dynamic>>> select(
    String table, {
    String? select,
    Map<String, dynamic>? filter,
  }) async {
    dynamic query = _supabase.from(table);

    if (select != null) {
      query = query.select(select);
    } else {
      query = query.select();
    }

    if (filter != null) {
      filter.forEach((key, value) {
        query = query.eq(key, value);
      });
    }

    return await query;
  }

  // Generic insert operation
  static Future<List<Map<String, dynamic>>> insert(
      String table, Map<String, dynamic> data) async {
    return await _supabase.from(table).insert(data).select();
  }

  // Generic update operation
  static Future<List<Map<String, dynamic>>> update(String table,
      Map<String, dynamic> data, Map<String, dynamic> filter) async {
    dynamic query = _supabase.from(table).update(data);

    filter.forEach((key, value) {
      query = query.eq(key, value);
    });

    return await query.select();
  }

  // Generic delete operation
  static Future<void> delete(String table, Map<String, dynamic> filter) async {
    dynamic query = _supabase.from(table).delete();

    filter.forEach((key, value) {
      query = query.eq(key, value);
    });

    await query;
  }
}
