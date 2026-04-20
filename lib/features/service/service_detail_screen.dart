import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/core/supabase/supabase_bootstrap.dart';
import 'package:rk_cell/data/service_orders_repository.dart';
import 'package:rk_cell/features/service/update_status_screen.dart';
import 'package:rk_cell/models/service_order_model.dart';
import 'package:rk_cell/core/utils/qc_device_type.dart';
import 'package:rk_cell/features/checklist/post_repair_checklist_screen.dart';
import 'package:rk_cell/features/documentation/post_repair_photo_screen.dart';
import 'package:rk_cell/features/receipt/digital_receipt_screen.dart';
import 'package:rk_cell/features/checklist/technician_checklist_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rk_cell/core/utils/phone_utils.dart';
import 'package:rk_cell/models/intake_draft.dart';
import 'package:rk_cell/models/service_status.dart';
import 'package:rk_cell/data/service_photos_repository.dart';
import 'package:rk_cell/core/theme/theme_manager.dart';
import 'package:rk_cell/core/utils/security_utils.dart';

class ServiceDetailScreen extends StatefulWidget {
  final String role;
  final String orderId;

  const ServiceDetailScreen({super.key, this.role = 'Admin', required this.orderId});

  @override
  State<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  ServiceOrderModel? _order;
  List<Map<String, dynamic>> _photos = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!SupabaseBootstrap.isReady) {
      setState(() {
        _loading = false;
        _error = 'Supabase offline';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final o = await ServiceOrdersRepository.instance.getById(widget.orderId);
      final p = await ServicePhotosRepository.instance.getPhotosForOrder(widget.orderId);
      if (!mounted) return;
      setState(() {
        _order = o;
        _photos = p;
        _loading = false;
        if (o == null) _error = 'Service tidak ditemukan';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = '$e';
      });
    }
  }

  String get technicianNote => (_order?.repairSummary?.isNotEmpty == true ? _order!.repairSummary! : _order?.technicianNotes) ?? '';

  void _showEditFinanceDialog() {
    final o = _order;
    if (o == null) return;
    final totalC = TextEditingController(text: o.totalCost != null ? o.totalCost!.toStringAsFixed(0) : '');
    final partsC = TextEditingController(text: o.partsCost != null ? o.partsCost!.toStringAsFixed(0) : '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Tagihan & modal', style: GoogleFonts.inter(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: totalC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Total tagihan ke pelanggan (Rp)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: partsC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Modal / sparepart (Rp)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final tv = totalC.text.replaceAll(RegExp(r'[^0-9]'), '');
              final pv = partsC.text.replaceAll(RegExp(r'[^0-9]'), '');
              final tc = tv.isEmpty ? null : double.tryParse(tv);
              final pc = pv.isEmpty ? null : double.tryParse(pv);
              final np = (tc != null) ? (tc - (pc ?? 0)) : null;
              final patch = <String, dynamic>{
                'total_cost': tc,
                'parts_cost': pc,
                'net_profit': np,
              };
              Navigator.pop(ctx);
              try {
                await ServiceOrdersRepository.instance.updateOrder(widget.orderId, patch);
                if (mounted) await _load();
              } catch (_) {}
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _showEditNoteDialog() {
    final TextEditingController controller = TextEditingController(text: technicianNote);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Technician Notes', style: GoogleFonts.inter(fontWeight: FontWeight.bold)),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Masukkan catatan teknisi...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () async {
              final t = controller.text;
              Navigator.pop(ctx);
              try {
                await ServiceOrdersRepository.instance.updateRepairNote(widget.orderId, t);
                if (mounted) await _load();
              } catch (_) {}
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2563EB), foregroundColor: Colors.white),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosSection() {
    final beforePhotos = _photos.where((p) => p['kind'] != 'after_repair').toList();
    final afterPhotos = _photos.where((p) => p['kind'] == 'after_repair').toList();

    if (beforePhotos.isEmpty && afterPhotos.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      margin: const EdgeInsets.only(bottom: 24),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.image, color: Color(0xFF16A34A), size: 20),
              ),
              const SizedBox(width: 16),
              Text(
                'Dokumentasi Foto',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (beforePhotos.isNotEmpty) ...[
            Text('Sebelum Perbaikan', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13, color: const Color(0xFF64748B))),
            const SizedBox(height: 12),
            _buildPhotoGrid(beforePhotos),
            const SizedBox(height: 20),
          ],
          if (afterPhotos.isNotEmpty) ...[
            Text('Sesudah Perbaikan', style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 13, color: const Color(0xFF64748B))),
            const SizedBox(height: 12),
            _buildPhotoGrid(afterPhotos),
          ],
        ],
      ),
    );
  }

  Widget _buildPhotoGrid(List<Map<String, dynamic>> photos) {
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: photos.length,
        itemBuilder: (context, index) {
          final p = photos[index];
          return FutureBuilder<String>(
            future: ServicePhotosRepository.instance.createSignedUrl(p['storage_path']),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Container(
                  width: 100,
                  margin: const EdgeInsets.only(right: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                );
              }
              return Container(
                width: 100,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  image: DecorationImage(
                    image: NetworkImage(snapshot.data!),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || _order == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Detail service'),
          leading: IconButton(
            icon: const Icon(LucideIcons.arrowLeft, color: Color(0xFF2563EB)),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(child: Text(_error ?? 'Tidak ada data')),
      );
    }
    final o = _order!;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardTheme.color ?? Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(LucideIcons.arrowLeft, color: Color(0xFF2563EB)),
          onPressed: () => Navigator.pop(context),
        ),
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
            children: [
            // Device Detail Card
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DEVICE DETAIL',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Colors.white.withOpacity(0.8),
                          letterSpacing: 1,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          o.status.labelId.toUpperCase(),
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    o.deviceLine,
                    style: GoogleFonts.inter(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildInfoItem(LucideIcons.hash, o.ticketNumber),
                      const SizedBox(width: 24),
                      _buildInfoItem(
                        LucideIcons.calendar,
                        o.createdAt != null
                            ? '${o.createdAt!.day}/${o.createdAt!.month}/${o.createdAt!.year}'
                            : '—',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Repair Timeline
            Container(
              padding: const EdgeInsets.all(24),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'REPAIR TIMELINE',
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF94A3B8),
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 32),
                  _buildTimeline(),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Customer Info Card
            Container(
              padding: const EdgeInsets.all(24),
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
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(LucideIcons.user, color: Color(0xFF2563EB), size: 20),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Customer Info',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _buildDetailRow('NAMA', o.memberName ?? '—'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'WHATSAPP',
                            style: GoogleFonts.inter(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.outline,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            o.memberWhatsappRaw ?? '—',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () async {
                          final waDigits = PhoneUtils.normalizeDigits(o.memberWhatsappRaw ?? '');
                          if (waDigits.isNotEmpty) {
                            final phone = PhoneUtils.formatForWhatsapp(waDigits);
                            final message = 'Halo ${o.memberName ?? 'Pelanggan'},\n\n'
                                'Saya dari *RK CELL SERVICE* ingin menginfokan perihal service *${o.deviceLine}* Anda.';
                            final encodedMessage = Uri.encodeComponent(message);
                            final url = Uri.parse('https://wa.me/$phone?text=$encodedMessage');
                            if (await canLaunchUrl(url)) {
                              await launchUrl(url, mode: LaunchMode.externalApplication);
                            }
                          }
                        },
                        child: Container(
                          height: 44,
                          width: 44,
                          decoration: BoxDecoration(
                            color: const Color(0xFF22C55E).withValues(alpha: 0.6),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(LucideIcons.messageSquare, color: Colors.white, size: 20),
                        ),
                      ),
                    ],
                  ),
                  if (o.memberAddress != null && o.memberAddress!.trim().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    _buildDetailRow('ALAMAT', o.memberAddress!.trim()),
                  ],
                  const SizedBox(height: 16),
                  _buildDetailRow('KELUHAN / KETERANGAN KERUSAKAN', o.complaint),
                  const SizedBox(height: 16),
                  _buildLockSection(o),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Initial Checklist Card (Kondisi Awal)
            Container(
              padding: const EdgeInsets.all(24),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(LucideIcons.clipboardList, color: Color(0xFFDC2626), size: 20),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        'Kondisi Awal Device',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  ..._initialChecklistSummary(o),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: _buildFinanceSummaryCard(o),
            ),

            // Technician Notes Card
            Container(
              padding: const EdgeInsets.all(24),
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF9C3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(LucideIcons.fileText, color: Color(0xFFA16207), size: 20),
                          ),
                          const SizedBox(width: 16),
                          Text(
                            'Technician Notes',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      if (widget.role == 'Teknisi' || widget.role == 'Admin')
                        IconButton(
                          icon: const Icon(LucideIcons.edit3, color: Color(0xFF2563EB), size: 20),
                          onPressed: _showEditNoteDialog,
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      technicianNote,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: const Color(0xFF475569),
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(LucideIcons.alertTriangle, color: Color(0xFFA16207), size: 14),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Technician Note akan tampil di sini jika sudah diisi.',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFFA16207),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            _buildPhotosSection(),

            const SizedBox(height: 24),

            // Action Buttons
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UpdateStatusScreen(orderId: widget.orderId),
                    ),
                  ).then((_) => _load());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Update Status',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            if (widget.role == 'Admin') ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                   onPressed: _showEditFinanceDialog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE2E8F0),
                    foregroundColor: const Color(0xFF1E293B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Edit Data',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            if (widget.role == 'Teknisi') ...[
              const SizedBox(height: 12),
              // Ceklis Awal Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TechnicianChecklistScreen(
                          serviceOrderId: widget.orderId,
                          deviceType: o.deviceType,
                          checklistType: ChecklistType.initial,
                          intakeDraft: IntakeDraft(
                            customerName: o.memberName ?? '',
                            whatsappRaw: o.memberWhatsappRaw ?? '',
                            whatsappNormalized: o.memberWhatsappRaw ?? '',
                            deviceLine: '${o.deviceBrand} ${o.deviceModel}',
                            complaint: o.complaint,
                            deviceTypeUi: o.deviceType,
                          ),
                        ),
                      ),
                    ).then((_) => _load());
                  },
                  icon: Icon(
                    o.initialChecklist != null ? LucideIcons.checkCircle : LucideIcons.clipboardList,
                    size: 18,
                    color: o.initialChecklist != null ? const Color(0xFF10B981) : const Color(0xFF2563EB),
                  ),
                  label: Text(
                    o.initialChecklist != null ? 'Ceklis Awal (Selesai)' : 'Ceklis Awal (Mulai)',
                    style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: o.initialChecklist != null ? const Color(0xFF10B981) : const Color(0xFF2563EB),
                    side: BorderSide(color: o.initialChecklist != null ? const Color(0xFF10B981) : const Color(0xFF2563EB)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PostRepairChecklistScreen(
                                orderId: widget.orderId,
                                role: widget.role,
                                deviceType: qcDeviceTypeLabel(o),
                                ticketLabel: o.ticketNumber,
                              ),
                            ),
                          ).then((saved) {
                            if (saved == true && mounted) _load();
                          });
                        },
                        icon: const Icon(LucideIcons.clipboardCheck, size: 18),
                        label: Text('Checklist akhir', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF2563EB),
                          side: const BorderSide(color: Color(0xFF2563EB)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => PostRepairPhotoScreen(orderId: widget.orderId)))
                              .then((_) => _load());
                        },
                        icon: const Icon(LucideIcons.camera, size: 18),
                        label: Text('Foto Hasil', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF10B981),
                          side: const BorderSide(color: Color(0xFF10B981)),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => PostRepairPhotoScreen(orderId: widget.orderId)))
                        .then((_) => _load());
                  },
                  icon: const Icon(LucideIcons.camera, size: 18),
                  label: Text('Foto Hasil', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF10B981),
                    side: const BorderSide(color: Color(0xFF10B981)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => DigitalReceiptScreen(orderId: widget.orderId)));
                },
                icon: const Icon(LucideIcons.fileText, size: 18),
                label: Text('Nota Digital', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF15803D),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 100), // Bottom padding
          ],
        ),
      ),
    ),
  );
}

  String _formatRp(double? v) {
    if (v == null) return '—';
    return 'Rp ${v.toStringAsFixed(0)}';
  }

  List<Widget> _initialChecklistSummary(ServiceOrderModel o) {
    final ic = o.initialChecklist;
    if (ic == null || ic.isEmpty) {
      return [
        Text(
          'Belum ada data ceklis awal.',
          style: GoogleFonts.inter(color: const Color(0xFF64748B), fontSize: 14),
        ),
      ];
    }
    if (ic['admin_intake'] == true) {
      return [
        Text(
          'Intake admin: tanpa ceklis kondisi awal di sini. Ceklis awal & akhir diisi teknisi.',
          style: GoogleFonts.inter(color: const Color(0xFF64748B), fontSize: 14, height: 1.5),
        ),
      ];
    }
    final cats = ic['categories'] ?? ic;
    if (cats is! Map) {
      return [
        Text(
          'Format ceklis tidak dikenali.',
          style: GoogleFonts.inter(color: const Color(0xFF64748B)),
        ),
      ];
    }
    final out = <Widget>[];
    for (final e in cats.entries) {
      final label = e.key.toString();
      final val = e.value;
      if (val is List && val.isNotEmpty) {
        for (final item in val) {
          out.add(_buildInitialCheckItem(label, item.toString(), false));
        }
      }
    }
    if (out.isEmpty) {
      return [
        Text(
          'Tidak ada item ceklis yang dicentang.',
          style: GoogleFonts.inter(color: const Color(0xFF64748B)),
        ),
      ];
    }
    return out;
  }

  Widget _buildFinanceSummaryCard(ServiceOrderModel o) {
    return Container(
      padding: const EdgeInsets.all(24),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'RINGKASAN LABA',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF94A3B8),
                  letterSpacing: 1,
                ),
              ),
              if (widget.role == 'Admin' || widget.role == 'Teknisi')
                TextButton(
                  onPressed: _showEditFinanceDialog,
                  child: Text('Edit biaya', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _financeRow('Laba kotor (omset)', _formatRp(o.grossProfit)),
          const SizedBox(height: 8),
          _financeRow('Modal / sparepart', _formatRp(o.partsCost)),
          const Divider(height: 24),
          _financeRow('Laba bersih (omset − modal)', _formatRp(o.netProfitAfterParts)),
          if (o.warrantyTerms != null) ...[
            const Divider(height: 24),
            _financeRow('Garansi Perbaikan', o.warrantyTerms!),
          ],
        ],
      ),
    );
  }

  Widget _financeRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B)),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B)),
        ),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.8), size: 16),
        const SizedBox(width: 8),
        Text(
          text,
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.9),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        const Divider(color: Color(0xFFF1F5F9), thickness: 1),
      ],
    );
  }

  Widget _buildInitialCheckItem(String category, String issues, bool isUrgent) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isUrgent ? const Color(0xFFFEF2F2) : const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isUrgent ? LucideIcons.alertCircle : LucideIcons.checkCircle,
              color: isUrgent ? const Color(0xFFDC2626) : const Color(0xFF94A3B8),
              size: 14,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF94A3B8),
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  issues,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isUrgent ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    final o = _order!;
    final statusIndex = _statusToIndex(o.status);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildTimelineStep('Menunggu', LucideIcons.check, statusIndex > 0, statusIndex >= 0),
        _buildTimelineConnector(statusIndex > 0),
        _buildTimelineStep('Diagnosa', LucideIcons.microscope, statusIndex > 1, statusIndex >= 1),
        _buildTimelineConnector(statusIndex > 1),
        _buildTimelineStep('Proses', LucideIcons.settings, statusIndex > 2, statusIndex >= 2),
        _buildTimelineConnector(statusIndex > 2),
        _buildTimelineStep('Selesai', LucideIcons.checkCircle, statusIndex >= 3, statusIndex >= 3),
      ],
    );
  }

  int _statusToIndex(ServiceStatus st) {
    switch (st) {
      case ServiceStatus.waiting: return 0;
      case ServiceStatus.diagnosis: return 1;
      case ServiceStatus.inProgress:
      case ServiceStatus.pending:
      case ServiceStatus.awaitingConfirmation: return 2;
      case ServiceStatus.completed: return 3;
      case ServiceStatus.cancelled:
      case ServiceStatus.cannotRepair: return -1;
    }
  }

  Widget _buildTimelineStep(String label, IconData icon, bool isCompleted, bool isActive) {
    Color mainColor = isCompleted || isActive ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0);
    return Column(
      children: [
        Container(
          height: 36,
          width: 36,
          decoration: BoxDecoration(
            color: isCompleted || isActive ? const Color(0xFF2563EB) : Theme.of(context).cardTheme.color ?? Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: mainColor,
              width: 2,
            ),
          ),
          child: Icon(
            icon,
            size: 18,
            color: isCompleted || isActive ? Colors.white : const Color(0xFFCBD5E1),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: isCompleted || isActive ? Theme.of(context).colorScheme.onSurface : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineConnector(bool isCompleted) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Container(
          height: 2,
          color: isCompleted ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
        ),
      ),
    );
  }

  Widget _buildLockSection(ServiceOrderModel o) {
    final lockType = o.deviceLockType?.toLowerCase() ?? 'none';
    String? decrypted = '—';
    if (o.deviceLockValue != null) {
      decrypted = SecurityUtils.decryptLockData(o.deviceLockValue!) ?? o.deviceLockNote ?? '—';
    } else if (o.deviceLockNote != null) {
      decrypted = o.deviceLockNote;
    }

    if (lockType == 'pattern' && decrypted != null && decrypted != '—') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'KUNCI POLA PERANGKAT',
            style: GoogleFonts.inter(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.outline,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).colorScheme.outline.withOpacity(0.1)),
            ),
            child: Row(
              children: [
                _buildPatternViewer(decrypted),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Urutan Pola:',
                        style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        decrypted.split('').join(' → '),
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF2563EB),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return _buildDetailRow('PIN / PASSWORD / AKSES', decrypted ?? '—');
  }

  Widget _buildPatternViewer(String pattern) {
    return Container(
      width: 100,
      height: 100,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: 9,
        itemBuilder: (context, index) {
          int node = index + 1;
          bool isSelected = pattern.contains(node.toString());
          int order = pattern.indexOf(node.toString()) + 1;
          
          return Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? const Color(0xFF2563EB) : Colors.grey[300],
            ),
            child: Center(
              child: isSelected 
                ? Text('$order', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold))
                : Container(width: 4, height: 4, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
            ),
          );
        },
      ),
    );
  }
}
