import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'package:rk_cell/data/service_orders_repository.dart';
import 'package:rk_cell/models/service_order_model.dart';
import 'package:rk_cell/core/utils/pdf_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rk_cell/core/utils/phone_utils.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:rk_cell/models/service_status.dart';

class DigitalReceiptScreen extends StatefulWidget {
  final String role;
  final String? orderId;
  const DigitalReceiptScreen({super.key, this.role = 'Admin', this.orderId});

  @override
  State<DigitalReceiptScreen> createState() => _DigitalReceiptScreenState();
}

class _DigitalReceiptScreenState extends State<DigitalReceiptScreen> {
  ServiceOrderModel? _order;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.orderId == null) {
      setState(() => _loading = false);
      return;
    }
    try {
      final o = await ServiceOrdersRepository.instance.getById(widget.orderId!);
      if (mounted) setState(() {
        _order = o;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _formatRp(double? v) {
    if (v == null) return '—';
    return 'Rp ${v.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final o = _order;
    if (o == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Nota Digital')),
        body: const Center(child: Text('Service tidak ditemukan')),
      );
    }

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
          'Nota Digital',
          style: GoogleFonts.inter(
            color: const Color(0xFF2563EB),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        actions: [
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
      body: Stack(
        children: [
          // Motif Abstract Blobs
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2563EB).withValues(alpha: 0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -50,
            left: -50,
            child: Container(
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF10B981).withValues(alpha: 0.05),
              ),
            ),
          ),
          // Motif Dotted Grid
          Positioned.fill(
            child: CustomPaint(
              painter: _GridPatternPainter(),
            ),
          ),
          // Content
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
            // Main Receipt Card
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 40,
                    bottom: 40,
                    child: Container(
                      width: 5,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2563EB),
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(10),
                          bottomRight: Radius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Color(0xFFF0FDF4),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(LucideIcons.checkCircle2, color: Color(0xFF16A34A), size: 32),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'NOTA SELESAI',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1E293B),
                            letterSpacing: 1.5,
                          ),
                        ),
                        Text(
                          o.ticketNumber,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const SizedBox(
                          width: 80,
                          child: Divider(color: Color(0xFFE2E8F0), thickness: 2),
                        ),
                        const SizedBox(height: 24),

                        // Customer Info
                        Row(
                          children: [
                            Expanded(child: _buildReceiptLabel('PELANGGAN', o.memberName ?? '—')),
                            Expanded(child: _buildReceiptLabel('PERANGKAT', o.deviceLine)),
                          ],
                        ),
                        const SizedBox(height: 32),
                        
                        // Initial Condition Section
                        if (o.initialChecklist != null) ...[
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'KONDISI AWAL (SAAT MASUK)',
                              style: GoogleFonts.inter(
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF64748B),
                                letterSpacing: 1.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._buildInitialChecklistSummary(o),
                          const SizedBox(height: 24),
                        ],

                        // Main Issue Summary
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TINDAKAN PERBAIKAN',
                                style: GoogleFonts.inter(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF64748B),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                o.repairSummary?.isNotEmpty == true
                                    ? o.repairSummary!
                                    : (o.technicianNotes?.isNotEmpty == true
                                        ? o.technicianNotes!
                                        : 'Belum ada catatan perbaikan.'),
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFF475569),
                                  height: 1.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        // QC Verification
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'HASIL QUALITY CONTROL',
                            style: GoogleFonts.inter(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF64748B),
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildQCResultRow('Perbaikan Selesai', o.status == ServiceStatus.completed),
                        _buildQCResultRow('Telah melalui Quality Control', o.finalChecklist != null),
                        
                        const SizedBox(height: 24),
                        const Divider(color: Color(0xFFE2E8F0)),
                        const SizedBox(height: 24),

                        _buildCostRow('Biaya Perbaikan', _formatRp(o.totalCost)),
                        const SizedBox(height: 24),
                        const Divider(color: Color(0xFFF1F5F9), thickness: 2),
                        const SizedBox(height: 24),

                        // Total
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'TOTAL BIAYA',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                            Text(
                              _formatRp(o.totalCost),
                              style: GoogleFonts.inter(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: const Color(0xFF2563EB),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        // Warranty Badge
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF9C3),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              const Icon(LucideIcons.shieldCheck, color: Color(0xFF854D0E), size: 24),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'MASA GARANSI',
                                      style: GoogleFonts.inter(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: const Color(0xFF854D0E),
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    Text(
                                      _warrantyText(o),
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: const Color(0xFF854D0E),
                                        fontWeight: FontWeight.w700,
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
                ],
              ),
            ),
            const SizedBox(height: 48),

            // Verification Section
            Column(
              children: [
                Container(
                  width: 160,
                  height: 160,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: QrImageView(
                      data: o.id,
                      version: QrVersions.auto,
                      size: 128,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 48),
                  child: Text(
                    'Simpan nota ini sebagai bukti garansi digital yang sah di RK CELL SERVICE.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF64748B),
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 48),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: OutlinedButton.icon(
                      onPressed: () => PdfService.generateFinalReceipt(o),
                      icon: const Icon(LucideIcons.download, size: 20),
                      label: Text('Simpan PDF', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1E293B),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SizedBox(
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final waDigits = PhoneUtils.normalizeDigits(o.memberWhatsappRaw ?? '');
                        if (waDigits.isNotEmpty) {
                          final phone = PhoneUtils.formatForWhatsapp(waDigits);
                          final message = 'Halo ${o.memberName ?? 'Pelanggan'},\n\n'
                              'Service perangkat *${o.deviceLine}* dengan nomor tiket *${o.ticketNumber}* telah *SELESAI*.\n\n'
                              'Total biaya: *${_formatRp(o.totalCost)}*.\n'
                              'Silakan simpan nota digital ini sebagai bukti garansi.\n\n'
                              'Terima kasih telah menggunakan layanan *RK CELL SERVICE*.';
                          
                          final encodedMessage = Uri.encodeComponent(message);
                          final url = Uri.parse('https://wa.me/$phone?text=$encodedMessage');
                          
                          if (await canLaunchUrl(url)) {
                            await launchUrl(url, mode: LaunchMode.externalApplication);
                          } else {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak dapat membuka WhatsApp')));
                            }
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nomor WhatsApp tidak valid')));
                        }
                      },
                      icon: const Icon(LucideIcons.share2, size: 20),
                      label: Text('WhatsApp', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF15803D),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
      ],
      ),
    );
  }

  Widget _buildQCResultRow(String label, bool isOk) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF475569)),
          ),
          Icon(
            isOk ? LucideIcons.checkCircle : LucideIcons.xCircle,
            color: isOk ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
            size: 16,
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptLabel(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: const Color(0xFF94A3B8), letterSpacing: 0.5),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
        ),
      ],
    );
  }

  Widget _buildCostRow(String item, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            item,
            style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF475569), fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          price,
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
        ),
      ],
    );
  }

  String _warrantyText(ServiceOrderModel o) {
    if (o.warrantyTerms == null || o.warrantyTerms == 'TANPA GARANSI') {
      return 'Tidak Ada Garansi';
    }
    
    final terms = o.warrantyTerms!;
    final daysMatch = RegExp(r'(\d+)').firstMatch(terms);
    if (daysMatch != null) {
      final days = int.parse(daysMatch.group(1)!);
      final base = o.completedAt ?? o.updatedAt ?? DateTime.now();
      final end = base.add(Duration(days: days));
      return '$terms (Berlaku s/d ${end.day}/${end.month}/${end.year})';
    }
    
    return terms;
  }

  List<Widget> _buildInitialChecklistSummary(ServiceOrderModel o) {
    final ic = o.initialChecklist;
    if (ic == null || ic.isEmpty) return [];
    
    // Check for different possible structures
    Map<String, dynamic> items = {};
    if (ic.containsKey('categories') && ic['categories'] is Map) {
      items = Map<String, dynamic>.from(ic['categories']);
    } else if (ic.containsKey('items') && ic['items'] is Map) {
      items = Map<String, dynamic>.from(ic['items']);
    } else {
      // Filter out metadata fields
      items = Map.fromEntries(ic.entries.where((e) => 
        !['admin_intake', 'intake_at', 'type', 'notes', 'completed_at', 'device_type', 'customer_signature_storage_path', 'customer_signature_captured_at'].contains(e.key)));
    }

    if (items.isEmpty) return [];

    final out = <Widget>[];
    for (final e in items.entries) {
      final label = e.key.toString();
      final val = e.value;
      List<String> issues = [];
      
      if (val is List) {
        issues = val.map((v) => v.toString()).where((s) => s != 'Normal' && s != 'Tidak Ada').toList();
      } else {
        final valStr = val?.toString() ?? 'Tidak Ada';
        if (valStr != 'Normal' && valStr != 'Tidak Ada') {
          issues = [valStr];
        }
      }

      if (issues.isNotEmpty) {
        out.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(LucideIcons.alertCircle, size: 12, color: Color(0xFF94A3B8)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${label.toUpperCase()}: ${issues.join(", ")}',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF475569),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }
    return out;
  }
}

class _GridPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFCBD5E1).withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    const spacing = 24.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.0, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
