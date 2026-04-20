import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/core/supabase/supabase_bootstrap.dart';
import 'package:rk_cell/data/service_orders_repository.dart';
import 'package:rk_cell/core/utils/qc_device_type.dart';
import 'package:rk_cell/features/checklist/post_repair_checklist_screen.dart';
import 'package:rk_cell/features/service/service_detail_screen.dart';
import 'package:rk_cell/models/service_order_model.dart';
import 'package:rk_cell/models/service_status.dart';
import 'package:rk_cell/features/documentation/post_repair_photo_screen.dart';
import 'package:rk_cell/features/receipt/intake_receipt_screen.dart';

class SearchServiceScreen extends StatefulWidget {
  final String role;

  /// Dari pintasan "Checklist Akhir": tap kartu langsung buka QC (bukan hanya detail).
  final bool focusChecklistAfterPick;
  
  final bool focusPhotoAfterPick;
  final bool focusIntakeReceipt;
  final String? initialQuery;

  const SearchServiceScreen({
    super.key,
    required this.role,
    this.focusChecklistAfterPick = false,
    this.focusPhotoAfterPick = false,
    this.focusIntakeReceipt = false,
    this.initialQuery,
  });

  @override
  State<SearchServiceScreen> createState() => _SearchServiceScreenState();
}

class _SearchServiceScreenState extends State<SearchServiceScreen> {
  final TextEditingController _searchController = TextEditingController();
  String activeFilter = 'Semua';
  String searchQuery = '';
  List<ServiceOrderModel> _all = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery != null) {
      _searchController.text = widget.initialQuery!;
      searchQuery = widget.initialQuery!.toLowerCase();
    }
    _load();
  }

  Future<void> _load() async {
    if (!SupabaseBootstrap.isReady) {
      setState(() => _loading = false);
      return;
    }
    setState(() => _loading = true);
    try {
      final list = await ServiceOrdersRepository.instance.listRecent(limit: 120);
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

  List<ServiceOrderModel> get filteredServices {
    return _all.where((s) {
      final matchFilter =
          activeFilter == 'Semua' || s.status.labelId == activeFilter;
      final q = searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          (s.memberName ?? '').toLowerCase().contains(q) ||
          (s.memberWhatsappRaw ?? '').toLowerCase().contains(q) ||
          s.deviceLine.toLowerCase().contains(q) ||
          s.ticketNumber.toLowerCase().contains(q);
      return matchFilter && matchSearch;
    }).toList();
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: Color(0xFF2563EB)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.focusChecklistAfterPick 
            ? 'QC akhir — pilih servis' 
            : widget.focusPhotoAfterPick
              ? 'Foto Hasil — pilih servis'
              : 'Pencarian Service',
          style: GoogleFonts.inter(color: const Color(0xFF2563EB), fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.refreshCw, color: Color(0xFF2563EB)),
            onPressed: _load,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            color: Colors.white,
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => searchQuery = val),
                    style: GoogleFonts.inter(fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Cari nama, no WA, perangkat, atau tiket...',
                      hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 14),
                      prefixIcon: const Icon(LucideIcons.search, color: Color(0xFF94A3B8)),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(LucideIcons.x, color: Color(0xFF94A3B8), size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => searchQuery = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      'Semua',
                      'Menunggu',
                      'Diagnosa',
                      'Proses',
                      'Pending',
                      'Menunggu konfirmasi',
                      'Selesai',
                      'Dibatalkan',
                      'Tidak bisa diperbaiki',
                    ].map(_buildFilterChip).toList(),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'HASIL PENCARIAN',
                  style: GoogleFonts.inter(
                      fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFF64748B), letterSpacing: 1),
                ),
                Text(
                  '${filteredServices.length} ditemukan',
                  style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF2563EB)),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filteredServices.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.search, color: const Color(0xFF94A3B8).withOpacity(0.5), size: 48),
                            const SizedBox(height: 16),
                            Text('Tidak ada hasil', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF94A3B8))),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: filteredServices.length,
                        itemBuilder: (context, index) {
                          final s = filteredServices[index];
                          return _buildServiceCard(s, context);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isActive = activeFilter == label;
    final st = ServiceStatus.fromIndonesiaLabel(label);
    final chipColor = label == 'Semua' ? const Color(0xFF2563EB) : (st != null ? _getStatusColor(st) : const Color(0xFF2563EB));

    return GestureDetector(
      onTap: () => setState(() => activeFilter = label),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? chipColor : chipColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.white : chipColor,
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard(ServiceOrderModel s, BuildContext context) {
    final statusColor = _getStatusColor(s.status);
    final dateStr = s.createdAt != null
        ? '${s.createdAt!.day}/${s.createdAt!.month}/${s.createdAt!.year}'
        : '—';
    return GestureDetector(
      onTap: () {
        if (widget.focusChecklistAfterPick && widget.role == 'Teknisi') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PostRepairChecklistScreen(
                orderId: s.id,
                role: widget.role,
                deviceType: qcDeviceTypeLabel(s),
                ticketLabel: s.ticketNumber,
              ),
            ),
          ).then((_) => _load());
        } else if (widget.focusPhotoAfterPick) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PostRepairPhotoScreen(role: widget.role, orderId: s.id),
            ),
          ).then((_) => _load());
        } else if (widget.focusIntakeReceipt) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => IntakeReceiptScreen(role: widget.role, orderId: s.id),
            ),
          ).then((_) => _load());
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ServiceDetailScreen(role: widget.role, orderId: s.id),
            ),
          ).then((_) => _load());
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border(left: BorderSide(color: statusColor, width: 4)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_icon(s), color: const Color(0xFF475569), size: 22),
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
                        child: Text(s.deviceLine,
                            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
                            overflow: TextOverflow.ellipsis),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          s.status.labelId,
                          style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w900, color: statusColor),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(s.memberName ?? '—',
                      style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B), fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(
                    '${s.memberWhatsappRaw ?? '—'} • $dateStr • ${s.ticketNumber}',
                    style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
