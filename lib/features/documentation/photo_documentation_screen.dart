import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/data/members_repository.dart';
import 'package:rk_cell/data/service_orders_repository.dart';
import 'package:rk_cell/data/service_photos_repository.dart';
import 'package:rk_cell/models/intake_draft.dart';
import 'package:rk_cell/features/receipt/intake_receipt_screen.dart';

class PhotoDocumentationScreen extends StatefulWidget {
  final String role;
  final IntakeDraft intakeDraft;
  final Map<String, dynamic> checklistPayload;

  /// PNG dari kanvas [Signature] (checklist); di-upload sebagai JPEG terkompresi, path disimpan di `initial_checklist`.
  final Uint8List? customerSignaturePng;

  const PhotoDocumentationScreen({
    super.key,
    required this.role,
    required this.intakeDraft,
    required this.checklistPayload,
    this.customerSignaturePng,
  });

  @override
  State<PhotoDocumentationScreen> createState() => _PhotoDocumentationScreenState();
}

class _PhotoDocumentationScreenState extends State<PhotoDocumentationScreen> {
  final _picker = ImagePicker();
  XFile? _front;
  XFile? _back;
  XFile? _damage;
  XFile? _extra;
  bool _uploading = false;

  Future<ImageSource?> _chooseImageSource() async {
    if (kIsWeb) return ImageSource.gallery;
    return showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(LucideIcons.camera),
              title: Text('Kamera', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(LucideIcons.image),
              title: Text('Galeri', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pick(void Function(XFile?) setFile) async {
    final source = await _chooseImageSource();
    if (source == null || !mounted) return;
    final x = await _picker.pickImage(source: source, imageQuality: 82);
    if (x != null) setState(() => setFile(x));
  }

  Future<void> _submit() async {
    if (_front == null || _back == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto depan dan belakang wajib.')),
      );
      return;
    }
    setState(() => _uploading = true);
    try {
      final d = widget.intakeDraft;
      final member = await MembersRepository.instance.upsertByWhatsapp(
        name: d.customerName,
        whatsappRaw: d.whatsappRaw,
        whatsappNormalized: d.whatsappNormalized,
        address: d.memberAddress,
      );
      final order = await ServiceOrdersRepository.instance.createIntake(
        memberId: member.id,
        deviceBrand: d.deviceBrand,
        deviceModel: d.deviceModel,
        deviceType: d.dbDeviceType,
        complaint: d.complaint,
        estimatedDoneAt: d.estimatedDoneAt,
        initialChecklist: widget.checklistPayload,
        deviceLockNote: d.deviceLockNote,
        deviceLockType: d.deviceLockType?.dbValue,
        deviceLockValue: d.deviceLockValue,
        partsCost: d.estimatedPartsCost,
      );

      var checklist = Map<String, dynamic>.from(widget.checklistPayload);
      final sig = widget.customerSignaturePng;
      if (sig != null && sig.isNotEmpty) {
        final path = await ServicePhotosRepository.instance.uploadCustomerSignature(
          serviceOrderId: order.id,
          signaturePngBytes: sig,
        );
        checklist['customer_signature_storage_path'] = path;
        checklist['customer_signature_captured_at'] = DateTime.now().toUtc().toIso8601String();
        await ServiceOrdersRepository.instance.updateOrder(order.id, {
          'initial_checklist': checklist,
        });
      }

      await ServicePhotosRepository.instance.uploadIfPresent(
        serviceOrderId: order.id,
        kind: 'front',
        file: _front,
      );
      await ServicePhotosRepository.instance.uploadIfPresent(
        serviceOrderId: order.id,
        kind: 'back',
        file: _back,
      );
      await ServicePhotosRepository.instance.uploadIfPresent(
        serviceOrderId: order.id,
        kind: 'damage',
        file: _damage,
      );
      if (_extra != null) {
        await ServicePhotosRepository.instance.uploadIntakePhoto(
          serviceOrderId: order.id,
          kind: 'damage',
          file: _extra!,
        );
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tersimpan: ${order.ticketNumber}')),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => IntakeReceiptScreen(orderId: order.id, role: widget.role),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal simpan: $e')),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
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
          'DOKUMENTASI FOTO',
          style: GoogleFonts.inter(
            color: const Color(0xFF2563EB),
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Progress Bar — Step 3 of 3
            Container(
              height: 4,
              width: double.infinity,
              color: const Color(0xFFE2E8F0),
              child: Container(
                height: 4,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF10B981)],
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'STEP 1: DATA AWAL',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                  Text(
                    'STEP 2: TTD',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                  Text(
                    'STEP 3: FOTO',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dokumentasi Foto',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Ambil foto depan, belakang, dan kerusakan perangkat. Foto akan disimpan sebagai bukti kondisi awal.',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF64748B),
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(child: _slot('DEPAN', _front, () => _pick((f) => _front = f))),
                  const SizedBox(width: 16),
                  Expanded(child: _slot('BELAKANG', _back, () => _pick((f) => _back = f))),
                ],
              ),
              const SizedBox(height: 24),
              _slot('KERUSAKAN', _damage, () => _pick((f) => _damage = f), tall: true),
              const SizedBox(height: 24),
              _slot('TAMBAHAN (opsional)', _extra, () => _pick((f) => _extra = f)),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _uploading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _uploading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(LucideIcons.uploadCloud, size: 20),
                            const SizedBox(width: 12),
                            Text(
                              'Simpan service & unggah foto',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
          ],
        ),
      ),
    );
  }

  Widget _slot(String label, XFile? file, VoidCallback onTap, {bool tall = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: tall ? 160 : 140,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9).withOpacity(0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: file == null || kIsWeb
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.camera, color: Color(0xFF94A3B8), size: 28),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    kIsWeb ? 'Ketuk (galeri)' : 'Ketuk — kamera / galeri',
                    style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8)),
                  ),
                ],
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(File(file.path), fit: BoxFit.cover),
                    Positioned(
                      bottom: 4,
                      left: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        color: Colors.black54,
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
