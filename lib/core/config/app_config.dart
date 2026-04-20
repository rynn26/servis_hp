/// Konfigurasi build: tiga varian aplikasi (satu codebase, satu database Supabase).
///
/// `flutter run` saja sudah memakai URL/key default dev di bawah.
/// Untuk proyek lain atau rilis: timpa dengan
/// `--dart-define=SUPABASE_URL=...` dan `--dart-define=SUPABASE_ANON_KEY=...`.
enum AppVariant {
  admin,
  monitoring,
  member,
}

class AppConfig {
  AppConfig._();

  static const String _variantRaw = String.fromEnvironment(
    'APP_VARIANT',
    defaultValue: 'admin',
  );

  /// Default = proyek dev lokal; bisa ditimpa `--dart-define=SUPABASE_URL=...`.
  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://qobrmwqrawkixdjevcji.supabase.co',
  );

  /// Default = anon key dev; jangan pakai service role di sini.
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFvYnJtd3FyYXdraXhkamV2Y2ppIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQzMzU4NjYsImV4cCI6MjA4OTkxMTg2Nn0.NZTsT_Aola1cGOr1H_ey7OvPZJUWOy8G6-tmSDWPox0',
  );

  static AppVariant get variant {
    switch (_variantRaw.toLowerCase()) {
      case 'monitoring':
      case 'display':
        return AppVariant.monitoring;
      case 'member':
      case 'customer':
        return AppVariant.member;
      case 'admin':
      default:
        return AppVariant.admin;
    }
  }

  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
