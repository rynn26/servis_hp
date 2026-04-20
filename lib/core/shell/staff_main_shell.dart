import 'package:flutter/material.dart';
import 'package:rk_cell/core/widgets/staff_bottom_navigation_bar.dart';
import 'package:rk_cell/features/dashboard/dashboard_screen.dart';
import 'package:rk_cell/features/management/member_management_screen.dart';
import 'package:rk_cell/features/profile/staff_profile_tab_screen.dart';
import 'package:rk_cell/features/service/service_history_screen.dart';
import 'package:rk_cell/models/staff_profile.dart';

/// Host utama staff: tab diganti dengan [IndexedStack] (tanpa `pushReplacement`).
class StaffMainShell extends StatefulWidget {
  final String role;
  final StaffProfile staffProfile;

  /// Tab yang dibuka pertama (0 = Home). Berguna untuk deep link / pintasan dari layar lain.
  final int initialTabIndex;

  const StaffMainShell({
    super.key,
    required this.role,
    required this.staffProfile,
    this.initialTabIndex = 0,
  });

  @override
  State<StaffMainShell> createState() => _StaffMainShellState();
}

class _StaffMainShellState extends State<StaffMainShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialTabIndex;
  }

  bool get _isAdmin => widget.role == 'Admin';

  List<Widget> get _pages {
    return [
      DashboardScreen(role: widget.role, staffProfile: widget.staffProfile),
      ServiceHistoryScreen(role: widget.role),
      if (_isAdmin) MemberManagementScreen(role: widget.role),
      StaffProfileTabScreen(role: widget.role, staffProfile: widget.staffProfile),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    final idx = _index.clamp(0, pages.length - 1);

    return Scaffold(
      body: IndexedStack(
        index: idx,
        children: pages,
      ),
      bottomNavigationBar: StaffBottomNavigationBar(
        role: widget.role,
        currentIndex: idx,
        onTabSelected: (i) => setState(() => _index = i),
      ),
    );
  }
}
