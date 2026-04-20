import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/data/service_photos_repository.dart';

class PostRepairPhotoScreen extends StatefulWidget {
  final String role;
  final String orderId;

  const PostRepairPhotoScreen({
    super.key, 
    this.role = 'Admin',
    required this.orderId,
  });

  @override
  State<PostRepairPhotoScreen> createState() => _PostRepairPhotoScreenState();
}

class _PostRepairPhotoScreenState extends State<PostRepairPhotoScreen> {
  final _picker = ImagePicker();
  XFile? _front;
  XFile? _back;
  XFile? _damage;
  XFile? _extra1;
  XFile? _extra2;
  XFile? _extra3;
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
        const SnackBar(content: Text('Minimal foto tampak depan dan belakang wajib diisi.')),
      );
      return;
    }
    setState(() => _uploading = true);
    try {
      await ServicePhotosRepository.instance.uploadIfPresent(
        serviceOrderId: widget.orderId,
        kind: 'post_repair_front',
        file: _front,
      );
      await ServicePhotosRepository.instance.uploadIfPresent(
        serviceOrderId: widget.orderId,
        kind: 'post_repair_back',
        file: _back,
      );
      await ServicePhotosRepository.instance.uploadIfPresent(
        serviceOrderId: widget.orderId,
        kind: 'post_repair_damage',
        file: _damage,
      );
      if (_extra1 != null) {
        await ServicePhotosRepository.instance.uploadIntakePhoto(
          serviceOrderId: widget.orderId,
          kind: 'post_repair_extra1',
          file: _extra1!,
        );
      }
      if (_extra2 != null) {
        await ServicePhotosRepository.instance.uploadIntakePhoto(
          serviceOrderId: widget.orderId,
          kind: 'post_repair_extra2',
          file: _extra2!,
        );
      }
      if (_extra3 != null) {
        await ServicePhotosRepository.instance.uploadIntakePhoto(
          serviceOrderId: widget.orderId,
          kind: 'post_repair_extra3',
          file: _extra3!,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto hasil perbaikan berhasil disimpan!')),
      );
      Navigator.pop(context, true); // return true indicating success
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan foto: $e')),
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
          'Foto Hasil Perbaikan',
          style: GoogleFonts.inter(color: const Color(0xFF2563EB), fontWeight: FontWeight.w700, fontSize: 18),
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
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'DOKUMENTASI SESUDAH',
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFF2563EB), letterSpacing: 1),
            ),
            const SizedBox(height: 8),
            Text(
              'Bukti Hasil Perbaikan',
              style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B)),
            ),
            Text(
              'Ambil foto perangkat setelah diperbaiki sebagai bukti kerja profesional.',
              style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 24),

            // Instruction Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF16A34A).withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(LucideIcons.info, color: Color(0xFF16A34A), size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Foto ini akan menjadi bukti hasil perbaikan yang bisa digunakan untuk klaim garansi dan referensi pelanggan.',
                      style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF15803D), fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Photo Slots
            Text(
              'FOTO WAJIB',
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFF64748B), letterSpacing: 1),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildComparisonSlot('Depan (Baru)', _front, () => _pick((f) => _front = f))),
                const SizedBox(width: 12),
                Expanded(child: _buildComparisonSlot('Belakang (Baru)', _back, () => _pick((f) => _back = f))),
              ],
            ),
            const SizedBox(height: 16),
            _buildComparisonSlot('Area Kerusakan (Sesudah diperbaiki)', _damage, () => _pick((f) => _damage = f)),
            
            const SizedBox(height: 32),
            Text(
              'FOTO TAMBAHAN (OPSIONAL)',
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFF64748B), letterSpacing: 1),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildComparisonSlot('Detail 1', _extra1, () => _pick((f) => _extra1 = f))),
                const SizedBox(width: 12),
                Expanded(child: _buildComparisonSlot('Detail 2', _extra2, () => _pick((f) => _extra2 = f))),
                const SizedBox(width: 12),
                Expanded(child: _buildComparisonSlot('Detail 3', _extra3, () => _pick((f) => _extra3 = f))),
              ],
            ),
            const SizedBox(height: 40),

            // Upload Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _uploading ? null : _submit,
                icon: _uploading 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(LucideIcons.upload, size: 20),
                label: Text(
                  _uploading ? 'Mengunggah...' : 'Simpan Dokumentasi', 
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: const Color(0xFF2563EB).withOpacity(0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonSlot(String label, XFile? file, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: file != null ? Colors.transparent : const Color(0xFFF0FDF4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: file != null ? const Color(0xFF16A34A) : const Color(0xFF16A34A).withOpacity(0.3),
            width: 1.5,
            style: BorderStyle.solid,
          ),
        ),
        child: file == null || kIsWeb
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      LucideIcons.camera, 
                      color: file != null ? const Color(0xFF16A34A) : const Color(0xFF16A34A).withOpacity(0.7), 
                      size: 28
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Text(
                        label, 
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                          fontSize: 10, 
                          color: const Color(0xFF16A34A), 
                          fontWeight: FontWeight.w600
                        )
                      ),
                    ),
                    Text(
                      kIsWeb && file == null ? 'Ketuk untuk pilih' : (file == null ? 'Tap untuk foto' : 'Selesai'), 
                      style: GoogleFonts.inter(fontSize: 9, color: const Color(0xFF16A34A).withOpacity(0.6))
                    ),
                  ],
                ),
              )
            : ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(File(file.path), fit: BoxFit.cover),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        color: Colors.black54,
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.inter(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500),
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
