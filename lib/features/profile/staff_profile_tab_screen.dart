import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/data/auth_repository.dart';
import 'package:rk_cell/models/staff_profile.dart';
import 'package:rk_cell/core/theme/theme_manager.dart';

/// Tab akun di shell utama staff (bukan layar push).
class StaffProfileTabScreen extends StatelessWidget {
  final String role;
  final StaffProfile staffProfile;

  const StaffProfileTabScreen({
    super.key,
    required this.role,
    required this.staffProfile,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardTheme.color ?? Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'Profil',
          style: GoogleFonts.inter(
            color: const Color(0xFF2563EB),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
          GestureDetector(
            onTap: () => ThemeManager.toggleTheme(context),
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark 
                    ? const Color(0xFF334155) 
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).brightness == Brightness.dark 
                      ? Colors.white10 
                      : const Color(0xFFE2E8F0),
                ),
              ),
              child: Icon(
                Theme.of(context).brightness == Brightness.dark 
                    ? LucideIcons.sun 
                    : LucideIcons.moon,
                color: Theme.of(context).brightness == Brightness.dark 
                    ? Colors.yellow 
                    : const Color(0xFF1E293B),
                size: 20,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: const Color(0xFFE2E8F0),
              child: Icon(LucideIcons.user, size: 48, color: Colors.grey.shade600),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            staffProfile.displayName.isEmpty ? 'Pengguna' : staffProfile.displayName,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Peran: ${staffProfile.role}',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF64748B)),
          ),
          Text(
            'Tampilan: $role',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 40),
          FilledButton.icon(
            onPressed: () => AuthRepository.instance.signOut(),
            icon: const Icon(LucideIcons.logOut, size: 20),
            label: Text('Keluar', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}
