import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase/supabase_bootstrap.dart';
import '../models/staff_profile.dart';

class AuthRepository {
  AuthRepository._();
  static final AuthRepository instance = AuthRepository._();

  SupabaseClient get _client {
    if (!SupabaseBootstrap.isReady) {
      throw StateError('Supabase belum diinisialisasi');
    }
    return Supabase.instance.client;
  }

  User? get currentUser => _client.auth.currentUser;

  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<StaffProfile?> fetchProfile() async {
    final uid = currentUser?.id;
    if (uid == null) return null;
    final row = await _client.from('profiles').select().eq('id', uid).maybeSingle();
    if (row == null) return null;
    return StaffProfile.fromMap(Map<String, dynamic>.from(row));
  }

  /// Trigger profil kadang telat; coba beberapa kali.
  Future<StaffProfile?> fetchProfileWithRetry({int attempts = 5}) async {
    for (var i = 0; i < attempts; i++) {
      final p = await fetchProfile();
      if (p != null) return p;
      await Future<void>.delayed(Duration(milliseconds: 200 * (i + 1)));
    }
    return null;
  }
}
