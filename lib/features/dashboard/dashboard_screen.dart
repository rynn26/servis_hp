import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/core/supabase/supabase_bootstrap.dart';
import 'package:rk_cell/data/auth_repository.dart';
import 'package:rk_cell/data/service_orders_repository.dart';
import 'package:rk_cell/features/service/add_service_screen.dart';
import 'package:rk_cell/features/service/service_detail_screen.dart';
import 'package:rk_cell/features/operations/monitoring_screen.dart';
import 'package:rk_cell/features/management/member_management_screen.dart';

import 'package:rk_cell/features/operations/pickup_screen.dart';
import 'package:rk_cell/features/service/search_service_screen.dart';
import 'package:rk_cell/features/dashboard/financial_dashboard_screen.dart';
import 'package:rk_cell/models/service_order_model.dart';
import 'package:rk_cell/models/service_status.dart';
import 'package:rk_cell/models/staff_profile.dart';
import 'package:rk_cell/core/theme/theme_manager.dart';

class DashboardScreen extends StatefulWidget {
  final String role;
  final StaffProfile? staffProfile;

  const DashboardScreen({super.key, this.role = 'Admin', this.staffProfile});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  DashboardSummary? _summary;
  List<ServiceOrderModel> _recent = [];

  String get role => widget.role;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!SupabaseBootstrap.isReady) return;
    try {
      final s = await ServiceOrdersRepository.instance.loadDashboardSummary();
      
      List<ServiceOrderModel> r;
      if (role == 'Teknisi') {
        r = await ServiceOrdersRepository.instance.listRecent(
          limit: 10,
          statuses: [
            ServiceStatus.waiting.dbValue,
            ServiceStatus.diagnosis.dbValue,
            ServiceStatus.inProgress.dbValue,
            ServiceStatus.pending.dbValue,
            ServiceStatus.awaitingConfirmation.dbValue,
          ],
        );
      } else {
        r = await ServiceOrdersRepository.instance.listRecent(limit: 8);
      }
      if (mounted) {
        setState(() {
          _summary = s;
          _recent = r;
        });
      }
    } catch (_) {
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardTheme.color ?? Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          'RK CELL',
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
          if (widget.staffProfile != null)
            PopupMenuButton<String>(
              icon: const Icon(LucideIcons.moreVertical, color: Color(0xFF2563EB)),
              onSelected: (v) async {
                if (v == 'out') {
                  await AuthRepository.instance.signOut();
                }
              },
              itemBuilder: (ctx) => [
                PopupMenuItem(
                  value: 'out',
                  child: Text('Keluar (${widget.staffProfile!.displayName})'),
                ),
              ],
            ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              radius: 18,
              backgroundImage: const AssetImage('assets/images/admin_profile.png'),
              backgroundColor: Colors.grey[200],
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting Section
              Text(
                'ADMIN SUMMARY',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2563EB),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Stack(
                children: [
                  Text(
                    role == 'Teknisi' ? 'Hello, Teknisi.' : 'Hello, Admin.',
                    style: GoogleFonts.inter(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  Positioned(
                    bottom: 4,
                    left: 0,
                    child: Container(
                      height: 4,
                      width: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'Total Service Today',
                      value: '${_summary?.todayServiceCount ?? 0}',
                      icon: LucideIcons.briefcase,
                      iconBg: const Color(0xFFEFF6FF),
                      iconColor: const Color(0xFF2563EB),
                      bgColor: Theme.of(context).cardTheme.color ?? Colors.white,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildSummaryCard(
                      title: 'Service Pending',
                      value: '${_summary?.pendingCount ?? 0}',
                      icon: LucideIcons.clipboardList,
                      iconBg: const Color(0xFFFEF9C3).withValues(alpha: 0.2),
                      iconColor: const Color(0xFFA16207),
                      bgColor: Theme.of(context).cardTheme.color ?? Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Stats Section
              role == 'Teknisi'
                  ? Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0F172A), Color(0xFF334155)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Stack(
                          children: [
                            Positioned(
                              right: -30,
                              top: -30,
                              child: Icon(LucideIcons.cpu,
                                  size: 140, color: Colors.white.withValues(alpha: 0.05)),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ANTREAN PERBAIKAN',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white.withValues(alpha: 0.8),
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${_summary?.pendingCount ?? 0} Devices',
                                    style: GoogleFonts.inter(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Menunggu perbaikan Anda',
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white.withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const FinancialDashboardScreen(),
                          ),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            children: [
                              Positioned(
                                right: -20,
                                top: -20,
                                child: Icon(LucideIcons.barChart3,
                                    size: 120, color: Colors.white.withValues(alpha: 0.1)),
                              ),
                              Positioned(
                                left: -40,
                                bottom: -40,
                                child: Container(
                                  width: 150,
                                  height: 150,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha: 0.05),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'PENDAPATAN',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white.withValues(alpha: 0.8),
                                            letterSpacing: 1,
                                          ),
                                        ),
                                        Icon(
                                          LucideIcons.arrowRight,
                                          color: Colors.white.withValues(alpha: 0.8),
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Rp ${(_summary?.todayRevenue ?? 0).toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}',
                                      style: GoogleFonts.inter(
                                        fontSize: 28,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(LucideIcons.calendar,
                                              color: Colors.white, size: 14),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Pendapatan hari ini',
                                            style: GoogleFonts.inter(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
              const SizedBox(height: 32),

              // Quick Actions
              Text(
                'Quick Actions',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 20),
              if (role == 'Admin') ...[
                // ─── Admin Quick Actions ───
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildQuickAction(
                      LucideIcons.plusCircle,
                      'Tambah\nService',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => AddServiceScreen(role: role)),
                        ).then((_) => _load());
                      },
                    ),
                    _buildQuickAction(
                      LucideIcons.userPlus,
                      'Tambah\nMember',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => MemberManagementScreen(role: role)),
                        ).then((_) => _load());
                      },
                    ),
                    _buildQuickAction(
                      LucideIcons.search,
                      'Cari\nService',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SearchServiceScreen(role: role)),
                        );
                      },
                    ),
                    _buildQuickAction(
                      LucideIcons.monitor,
                      'Monitor\nAntrian',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => MonitoringScreen(standalone: false, role: role)),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildQuickAction(
                      LucideIcons.packageOpen,
                      'Ambil\nHP',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => PickupScreen(role: role)),
                        );
                      },
                    ),
                    _buildQuickAction(
                      LucideIcons.camera,
                      'Foto\nHasil',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SearchServiceScreen(role: role, focusPhotoAfterPick: true)),
                        );
                      },
                    ),
                    _buildQuickAction(
                      LucideIcons.stickyNote,
                      'Nota\nMasuk',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SearchServiceScreen(role: widget.role, focusIntakeReceipt: true)),
                        );
                      },
                    ),
                    // Invisible spacer for alignment
                    Opacity(
                      opacity: 0,
                      child: _buildQuickAction(LucideIcons.plus, ''),
                    ),
                  ],
                ),
              ] else ...[
                // ─── Teknisi Quick Actions ───
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildQuickAction(
                      LucideIcons.search,
                      'Cari\nService',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SearchServiceScreen(role: role)),
                        );
                      },
                    ),
                    _buildQuickAction(
                      LucideIcons.clipboardList,
                      'Checklist\nAwal',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SearchServiceScreen(role: role, focusChecklistAfterPick: true),
                          ),
                        );
                      },
                    ),
                    _buildQuickAction(
                      LucideIcons.clipboardCheck,
                      'Checklist\nAkhir',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => SearchServiceScreen(role: role, focusChecklistAfterPick: true),
                          ),
                        );
                      },
                    ),
                    _buildQuickAction(
                      LucideIcons.monitor,
                      'Monitor\nAntrian',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => MonitoringScreen(standalone: false, role: role)),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildQuickAction(
                      LucideIcons.camera,
                      'Foto\nHasil',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SearchServiceScreen(role: role, focusPhotoAfterPick: true)),
                        );
                      },
                    ),
                    _buildQuickAction(
                      LucideIcons.stickyNote,
                      'Nota\nMasuk',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SearchServiceScreen(role: widget.role, focusIntakeReceipt: true)),
                        );
                      },
                    ),
                    // Invisible spacers for alignment
                    Opacity(
                      opacity: 0,
                      child: _buildQuickAction(LucideIcons.plus, ''),
                    ),
                    Opacity(
                      opacity: 0,
                      child: _buildQuickAction(LucideIcons.plus, ''),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 32),

              // Recent Services
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Services',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => SearchServiceScreen(role: widget.role)),
                      );
                    },
                    child: Text(
                      'View All',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF2563EB),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_recent.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    'Belum ada service. Tambah dari menu cepat.',
                    style: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
                  ),
                )
              else
                ..._recent.map(_tileFromOrder),
              const SizedBox(height: 80), // Padding for FAB
            ],
          ),
        ),
      ),
      floatingActionButton: role == 'Admin'
          ? FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AddServiceScreen(role: role)),
                ).then((_) => _load());
              },
              backgroundColor: const Color(0xFF2563EB),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: const Icon(LucideIcons.plus, color: Colors.white, size: 28),
            )
          : null,
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    Color? bgColor,
  }) {
    final effectiveBgColor = bgColor ?? Theme.of(context).cardTheme.color ?? Colors.white;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: effectiveBgColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -15,
              bottom: -15,
              child: Icon(icon, size: 90, color: iconColor.withValues(alpha: 0.05)),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: iconBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: iconColor, size: 24),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: GoogleFonts.inter(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: Theme.of(context).colorScheme.onSurface, size: 24),
          ),
          const SizedBox(height: 12),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _tileFromOrder(ServiceOrderModel o) {
    return _buildRecentServiceItem(
      o.memberName ?? 'Umum',
      '${o.deviceBrand} ${o.deviceModel}',
      LucideIcons.smartphone,
      const Color(0xFF2563EB),
      o.status.dbValue.toUpperCase(),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ServiceDetailScreen(orderId: o.id, role: role),
          ),
        ).then((_) => _load());
      },
    );
  }

  Widget _buildRecentServiceItem(
    String title,
    String subtitle,
    IconData icon,
    Color brandColor,
    String status, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(color: brandColor, width: 4),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7), size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF94A3B8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(status).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: _getStatusColor(status),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'WAITING': return const Color(0xFF64748B);
      case 'DIAGNOSIS': return const Color(0xFFF59E0B);
      case 'IN_PROGRESS': return const Color(0xFF2563EB);
      case 'PENDING': return const Color(0xFFEF4444);
      case 'AWAITING_CONFIRMATION': return const Color(0xFF8B5CF6);
      case 'COMPLETED': return const Color(0xFF10B981);
      case 'PICKED_UP': return const Color(0xFF0F172A);
      default: return Colors.grey;
    }
  }
}
