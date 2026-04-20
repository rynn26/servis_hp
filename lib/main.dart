import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/auth/auth_gate.dart';
import 'core/config/app_config.dart';
import 'core/supabase/supabase_bootstrap.dart';
import 'features/dashboard/member_home_screen.dart';

import 'core/theme/theme_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseBootstrap.init();
  await ThemeManager.init();
  runApp(const RKCellApp());
}

class RKCellApp extends StatelessWidget {
  const RKCellApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeManager.themeMode,
      builder: (context, mode, child) {
        return MaterialApp(
          title: 'RK CELL',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF2563EB),
              primary: const Color(0xFF2563EB),
              surface: const Color(0xFFF8FAFC),
            ),
            textTheme: GoogleFonts.interTextTheme(ThemeData.light().textTheme),
            cardTheme: const CardThemeData(
              color: Colors.white,
              elevation: 0,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              brightness: Brightness.dark,
              seedColor: const Color(0xFF2563EB),
              primary: const Color(0xFF3B82F6),
              surface: const Color(0xFF0F172A),
              onSurface: Colors.white,
            ),
            textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
            scaffoldBackgroundColor: const Color(0xFF0F172A),
            cardTheme: const CardThemeData(
              color: Color(0xFF1E293B),
              elevation: 0,
            ),
          ),
          themeMode: mode,
          home: switch (AppConfig.variant) {
            AppVariant.admin => const AuthGate(),
            AppVariant.monitoring => const AuthGate(requireMonitorRole: true),
            AppVariant.member => const MemberHomeScreen(standalone: true),
          },
        );
      },
    );
  }
}
