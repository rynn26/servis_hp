import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';

import 'package:rk_cell/data/service_orders_repository.dart';
import 'package:rk_cell/models/service_order_model.dart';
import 'package:rk_cell/core/utils/pdf_service.dart';

import 'package:url_launcher/url_launcher.dart';
import 'package:rk_cell/core/utils/phone_utils.dart';
import 'package:qr_flutter/qr_flutter.dart';

class IntakeReceiptScreen extends StatefulWidget {
  final String role;
  final String? orderId;
  const IntakeReceiptScreen({super.key, this.role = 'Admin', this.orderId});

  @override
  State<IntakeReceiptScreen> createState() => _IntakeReceiptScreenState();
}

class _IntakeReceiptScreenState extends State<IntakeReceiptScreen> {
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

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final o = _order;
    if (o == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Nota Penerimaan')),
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
          'Nota Penerimaan',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Receipt Header
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color ?? Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Blue sidebar accent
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
                        // Store Header
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Color(0xFFEFF6FF),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(LucideIcons.smartphone, color: Color(0xFF2563EB), size: 28),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'RK CELL SERVICE',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            color: const Color(0xFF2563EB),
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'TANDA TERIMA SERVICE',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Theme.of(context).colorScheme.onSurface,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          o.ticketNumber,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          o.createdAt != null ? '${o.createdAt!.day}/${o.createdAt!.month}/${o.createdAt!.year}' : '—',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4),
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: 80,
                          child: Divider(color: Theme.of(context).dividerColor, thickness: 2),
                        ),
                        const SizedBox(height: 24),

                        // Customer Info
                        Row(
                          children: [
                            Expanded(child: _buildLabel('NAMA PELANGGAN', o.memberName ?? '—')),
                            Expanded(child: _buildLabel('NO. WHATSAPP', o.memberWhatsappRaw ?? '—')),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // Device Info
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.surfaceVariant,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(LucideIcons.smartphone, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 18),
                                  const SizedBox(width: 8),
                                  Text(
                                    'PERANGKAT',
                                    style: GoogleFonts.inter(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                o.deviceLine,
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tipe: ${o.deviceType}',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Keluhan
                        _buildSectionTitle('KELUHAN PELANGGAN'),
                        const SizedBox(height: 8),
                        _buildIssueBox(o.complaint),
                        
                        const SizedBox(height: 24),
                        Divider(color: Theme.of(context).dividerColor),
                        const SizedBox(height: 24),

                        _buildSectionTitle('RINGKASAN CEKLIS AWAL'),
                        const SizedBox(height: 16),
                        Builder(
                          builder: (context) {
                            final ic = o.initialChecklist;
                            if (ic == null || ic.isEmpty) return Text('Belum ada ceklis', style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)));
                            Map<String, dynamic> items = {};
                            if (ic.containsKey('categories') && ic['categories'] is Map) {
                              items = Map<String, dynamic>.from(ic['categories']);
                            } else if (ic.containsKey('items') && ic['items'] is Map) {
                              items = Map<String, dynamic>.from(ic['items']);
                            } else {
                              items = Map.fromEntries(ic.entries.where((e) => e.key != 'admin_intake' && e.key != 'intake_at' && e.key != 'type' && e.key != 'notes' && e.key != 'completed_at' && e.key != 'device_type' && e.key != 'customer_signature_storage_path' && e.key != 'customer_signature_captured_at'));
                            }
                            if (items.isEmpty) return Text('Belum ada ceklis', style: GoogleFonts.inter(fontSize: 12, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.4)));
                            
                            return Column(
                              children: items.entries.map((e) {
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
                                
                                if (issues.isEmpty) return const SizedBox.shrink();
                                return _buildCategorizedCheck(e.key.toUpperCase(), issues, isWarning: true);
                              }).toList(),
                            );
                          },
                        ),

                        const SizedBox(height: 24),
                        Divider(color: Theme.of(context).dividerColor),
                        const SizedBox(height: 24),

                        // Estimasi
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Icon(LucideIcons.clock, color: Theme.of(context).colorScheme.primary, size: 24),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'ESTIMASI SELESAI',
                                      style: GoogleFonts.inter(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: Theme.of(context).colorScheme.primary,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    Text(
                                      o.estimatedDoneAt != null ? '${o.estimatedDoneAt!.day}/${o.estimatedDoneAt!.month}/${o.estimatedDoneAt!.year}' : 'Belum diatur',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Theme.of(context).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Disclaimer
                        Text(
                          'Dengan tanda terima ini, pelanggan menyetujui kondisi awal perangkat yang telah diverifikasi bersama.',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // QR Code
            _buildQRCode(o.id),
            
            const SizedBox(height: 40),

            // Action Buttons
            _buildActionButtons(o),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 9,
          fontWeight: FontWeight.w800,
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildIssueBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 13,
          color: Theme.of(context).colorScheme.error,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildCategorizedCheck(String category, List<String> issues, {required bool isWarning}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isWarning ? Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.3) : Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isWarning ? LucideIcons.alertCircle : LucideIcons.checkCircle,
              color: isWarning ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary,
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
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                  ),
                ),
                Text(
                  issues.join(', '),
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5), letterSpacing: 0.5),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface),
        ),
      ],
    );
  }

  Widget _buildQRCode(String orderId) {
    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color ?? Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 20,
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: QrImageView(
              data: orderId,
              version: QrVersions.auto,
              size: 96,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Scan QR untuk cek status perbaikan',
          style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8)),
        ),
      ],
    );
  }

  Widget _buildActionButtons(ServiceOrderModel o) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 56,
            child: OutlinedButton.icon(
              onPressed: () => PdfService.generateIntakeReceipt(o),
              icon: const Icon(LucideIcons.printer, size: 20),
              label: Text('Cetak Nota', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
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
                  final estStr = o.estimatedDoneAt != null 
                    ? '${o.estimatedDoneAt!.day}/${o.estimatedDoneAt!.month}/${o.estimatedDoneAt!.year}' 
                    : 'Belum diatur';
                  
                  final message = 'Halo ${o.memberName ?? 'Pelanggan'},\n\n'
                      'Perangkat *${o.deviceLine}* dengan nomor tiket *${o.ticketNumber}* telah kami terima untuk diperbaiki.\n\n'
                      'Estimasi selesai: *$estStr*.\n'
                      'Terima kasih telah menggunakan layanan *RK CELL SERVICE*.';
                  
                  final encodedMessage = Uri.encodeComponent(message);
                  final url = Uri.parse('https://wa.me/$phone?text=$encodedMessage');

                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  } else {
                    if (mounted) {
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
    );
  }
}
