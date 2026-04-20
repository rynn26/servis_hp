import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/data/service_orders_repository.dart';
import 'package:rk_cell/features/service/service_detail_screen.dart';
import 'package:rk_cell/models/service_order_model.dart';
import 'package:rk_cell/models/service_status.dart';
import 'package:rk_cell/core/theme/theme_manager.dart';

class ServiceHistoryScreen extends StatefulWidget {
  final String role;
  const ServiceHistoryScreen({super.key, this.role = 'Admin'});

  @override
  State<ServiceHistoryScreen> createState() => _ServiceHistoryScreenState();
}

class _ServiceHistoryScreenState extends State<ServiceHistoryScreen> {
  String activeFilter = 'Semua';
  List<ServiceOrderModel> _all = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await ServiceOrdersRepository.instance.listHistory(limit: 200);
      if (mounted) {
        setState(() {
          _all = list;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<ServiceOrderModel> get filteredList {
    return _all.where((s) {
      if (activeFilter == 'Semua') return true;
      if (activeFilter == 'Selesai') return s.status == ServiceStatus.completed;
      if (activeFilter == 'Sudah Diambil') return s.finalReceiptPrintedAt != null;
      if (activeFilter == 'Batal') return s.status == ServiceStatus.cancelled;
      if (activeFilter == 'Lainnya') return s.status != ServiceStatus.completed && s.status != ServiceStatus.cancelled;
      return true;
    }).toList();
  }

  String _formatRp(double val) {
    String str = val.toInt().toString();
    String res = '';
    int count = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      if (count == 3) {
        res = '.$res';
        count = 0;
      }
      res = str[i] + res;
      count++;
    }
    return 'Rp $res';
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return '—';
    final local = dt.toLocal();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${local.day.toString().padLeft(2, '0')} ${months[local.month - 1]} ${local.year}';
  }

  Color _getStatusColor(ServiceStatus st) {
    switch (st) {
      case ServiceStatus.waiting:
        return const Color(0xFF94A3B8);
      case ServiceStatus.diagnosis:
        return const Color(0xFF3B82F6);
      case ServiceStatus.inProgress:
        return const Color(0xFF2563EB);
      case ServiceStatus.pending:
        return const Color(0xFFF59E0B);
      case ServiceStatus.awaitingConfirmation:
        return const Color(0xFFF97316);
      case ServiceStatus.completed:
        return const Color(0xFF10B981);
      case ServiceStatus.cancelled:
        return const Color(0xFFEF4444);
      case ServiceStatus.cannotRepair:
        return const Color(0xFF64748B);
    }
  }

  IconData _icon(ServiceOrderModel s) {
    final line = s.deviceLine.toLowerCase();
    if (line.contains('mac') || line.contains('laptop')) return LucideIcons.laptop;
    if (line.contains('ipad') || line.contains('tablet')) return LucideIcons.tablet;
    return LucideIcons.smartphone;
  }

  @override
  Widget build(BuildContext context) {
    final currentMonthTotal = _all.where((s) {
      final dt = s.finalChecklistCompletedAt ?? s.createdAt ?? DateTime.now();
      final now = DateTime.now();
      return s.status == ServiceStatus.completed &&
          dt.month == now.month &&
          dt.year == now.year;
    }).fold<double>(0, (prev, s) => prev + (s.totalCost ?? 0));

    final currentMonthCompleted = _all.where((s) {
      final dt = s.finalChecklistCompletedAt ?? s.createdAt ?? DateTime.now();
      final now = DateTime.now();
      return s.status == ServiceStatus.completed &&
          dt.month == now.month &&
          dt.year == now.year;
    }).length;

    final monthNames = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    final monthName = monthNames[DateTime.now().month - 1].toUpperCase();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardTheme.color ?? Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: Color(0xFF2563EB)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Service Manager',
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
              Text(
                'RIWAYAT SERVICE',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF2563EB),
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Lacak riwayat perbaikan.',
                style: GoogleFonts.inter(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E293B),
                ),
              ),
              Text(
                'Catatan komprehensif dari semua perangkat yang telah selesai dikerjakan atau dibatalkan.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 32),

              // Filter Tabs
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterTab('Semua'),
                    _buildFilterTab('Sudah Diambil'),
                    _buildFilterTab('Selesai'),
                    _buildFilterTab('Batal'),
                    _buildFilterTab('Lainnya'),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // History List
              if (_loading)
                const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
              else if (filteredList.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Icon(LucideIcons.history, color: const Color(0xFF94A3B8).withOpacity(0.5), size: 48),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada riwayat',
                          style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ...filteredList.map((s) => _buildHistoryItem(s, context)),

              const SizedBox(height: 24),

              // Monthly Summary Banner
              if (!_loading)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2563EB).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'REKAP PERBAIKAN $monthName',
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white.withOpacity(0.8),
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _formatRp(currentMonthTotal),
                              style: GoogleFonts.inter(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$currentMonthCompleted Unit Berhasil Diperbaiki',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.9),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(LucideIcons.trendingUp, color: Colors.white, size: 24),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTab(String label) {
    bool isActive = activeFilter == label;
    return GestureDetector(
      onTap: () => setState(() => activeFilter = label),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
          borderRadius: BorderRadius.circular(16),
          boxShadow: isActive ? [
            BoxShadow(
              color: const Color(0xFF2563EB).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ] : null,
        ),
        child: Row(
          children: [
            if (isActive) const Icon(LucideIcons.check, color: Colors.white, size: 16),
            if (isActive) const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isActive ? Colors.white : const Color(0xFF475569),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryItem(ServiceOrderModel s, BuildContext context) {
    final statusColor = _getStatusColor(s.status);
    final date = _formatDate(s.finalChecklistCompletedAt ?? s.createdAt);
    
    final priceLabel = s.status == ServiceStatus.completed ? 'Total Perbaikan' : 'Total Biaya';
    final price = _formatRp(s.totalCost ?? 0);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ServiceDetailScreen(role: widget.role, orderId: s.id)),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(_icon(s), color: const Color(0xFF2563EB), size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              s.deviceLine,
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF1E293B),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              s.status.labelId,
                              style: GoogleFonts.inter(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                color: statusColor,
                              ),
                            ),
                          ),
                          if (s.finalReceiptPrintedAt != null) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF15803D).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'SUDAH DIAMBIL',
                                style: GoogleFonts.inter(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  color: const Color(0xFF15803D),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(LucideIcons.calendar, color: Color(0xFF94A3B8), size: 14),
                          const SizedBox(width: 4),
                          Text(
                            date,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: const Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(color: Color(0xFFF1F5F9)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  priceLabel,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
                Text(
                  price,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF2563EB),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
