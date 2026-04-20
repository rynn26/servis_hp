import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/auth_repository.dart';
import '../../features/auth/login_screen.dart';
import '../../core/shell/staff_main_shell.dart';
import '../../features/operations/monitoring_screen.dart';
import '../../models/staff_profile.dart';

/// Setelah login: dashboard atau monitoring (sesuai peran di tabel `profiles`).
class AuthGate extends StatelessWidget {
  const AuthGate({super.key, this.requireMonitorRole = false});

  final bool requireMonitorRole;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: AuthRepository.instance.onAuthStateChange,
      builder: (context, snapshot) {
        final session = AuthRepository.instance.currentUser;
        if (session == null) {
          return LoginScreen(monitorOnly: requireMonitorRole);
        }

        return FutureBuilder<StaffProfile?>(
          key: ValueKey(session.id),
          future: AuthRepository.instance.fetchProfileWithRetry(),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final profile = snap.data;
            if (profile == null) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Profil staff tidak ditemukan. Pastikan migrasi SQL sudah dijalankan dan user punya baris di tabel profiles.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => AuthRepository.instance.signOut(),
                          child: const Text('Keluar'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            if (requireMonitorRole && profile.role != 'monitor') {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Varian ini hanya untuk akun Monitoring.'),
                        const SizedBox(height: 16),
                        FilledButton(
                          onPressed: () => AuthRepository.instance.signOut(),
                          child: const Text('Ganti akun'),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            if (profile.role == 'monitor') {
              return MonitoringScreen(standalone: true, role: profile.uiRole);
            }

            return StaffMainShell(
              role: profile.uiRole,
              staffProfile: profile,
            );
          },
        );
      },
    );
  }
}
