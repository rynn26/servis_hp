import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';

/// Inisialisasi Supabase (opsional jika URL/key belum diisi — UI tetap jalan mode demo).
class SupabaseBootstrap {
  SupabaseBootstrap._();

  static bool _initialized = false;

  static bool get isReady => _initialized;

  static Future<void> init() async {
    if (_initialized) return;
    if (!AppConfig.hasSupabase) {
      debugPrint(
        'Supabase: SUPABASE_URL / SUPABASE_ANON_KEY kosong — jalankan dengan --dart-define.',
      );
      return;
    }
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
    _initialized = true;
  }
}
