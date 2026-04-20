import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
/// Bottom bar untuk [StaffMainShell]. Hanya memanggil [onTabSelected] — tidak memakai navigator.
class StaffBottomNavigationBar extends StatelessWidget {
  final String role;
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const StaffBottomNavigationBar({
    super.key,
    required this.role,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == 'Admin';
    final items = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(icon: Icon(LucideIcons.home), label: 'Home'),
      const BottomNavigationBarItem(icon: Icon(LucideIcons.history), label: 'History'),
      if (isAdmin) const BottomNavigationBarItem(icon: Icon(LucideIcons.users), label: 'Member'),
      const BottomNavigationBarItem(icon: Icon(LucideIcons.user), label: 'Profile'),
    ];

    final max = items.length - 1;
    final idx = currentIndex.clamp(0, max);

    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF2563EB),
        unselectedItemColor: const Color(0xFF94A3B8),
        currentIndex: idx,
        onTap: (i) {
          if (i == idx) return;
          onTabSelected(i);
        },
        selectedLabelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
        items: items,
      ),
    );
  }
}
