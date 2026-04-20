import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/core/nfc/nfc_service.dart';
import 'package:rk_cell/core/qr/qr_scanner_screen.dart';
import 'package:rk_cell/core/supabase/supabase_bootstrap.dart';
import 'package:rk_cell/core/utils/phone_utils.dart';
import 'package:rk_cell/core/utils/security_utils.dart';
import 'package:rk_cell/data/members_repository.dart';
import 'package:rk_cell/features/service/customer_signature_screen.dart';
import 'package:rk_cell/features/member/member_registration_dialog.dart';
import 'package:rk_cell/models/device_lock_type.dart';
import 'package:rk_cell/models/intake_draft.dart';


class AddServiceScreen extends StatefulWidget {
  final String role;
  const AddServiceScreen({super.key, this.role = 'Admin'});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  String selectedEstimation = '1 HARI';
  String selectedDeviceType = 'Android';
  DeviceLockType selectedLockType = DeviceLockType.none;
  final _wa = TextEditingController();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _lockValue = TextEditingController();
  final _partsCost = TextEditingController();
  final _device = TextEditingController();
  final _complaint = TextEditingController();
  bool? _memberFound;
  bool _isNfcScanning = false;



  @override
  void dispose() {
    _wa.dispose();
    _name.dispose();
    _address.dispose();
    _lockValue.dispose();
    _partsCost.dispose();
    _device.dispose();
    _complaint.dispose();
    NfcService.stopSession();
    super.dispose();
  }

  double? _parseOptionalRupiah(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return null;
    return double.tryParse(digits);
  }

  Future<void> _onWaChanged() async {
    final digits = PhoneUtils.normalizeDigits(_wa.text);
    if (!PhoneUtils.isValidIndonesiaLength(digits)) {
      setState(() => _memberFound = null);
      return;
    }
    if (!SupabaseBootstrap.isReady) return;
    try {
      final m = await MembersRepository.instance.findByWhatsappNormalized(digits);
      if (!mounted) return;
      setState(() {
        _memberFound = m != null;
        if (m != null) {
          _name.text = m.name;
          final addr = m.address?.trim();
          if (addr != null && addr.isNotEmpty && _address.text.trim().isEmpty) {
            _address.text = addr;
          }
        }
      });
    } catch (_) {
      if (mounted) setState(() => _memberFound = null);
    }
  }

  Future<void> _scanNfc() async {
    if (!await NfcService.isAvailable()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('NFC tidak tersedia di perangkat ini')),
      );
      return;
    }

    // Tampilkan dialog instruksi agar user tahu harus menempelkan kartu
    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => WillPopScope(
        onWillPop: () async {
          NfcService.stopSession();
          return true;
        },
        child: AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  LucideIcons.wifi,
                  size: 64,
                  color: Color(0xFF10B981),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Siap Scan',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Tempelkan KTP atau Tag NFC Anda di bagian belakang HP',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: const Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: () {
                  NfcService.stopSession();
                  Navigator.pop(context);
                },
                child: Text(
                  'Batal',
                  style: GoogleFonts.inter(
                    color: const Color(0xFF64748B),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      final uid = await NfcService.readMemberUid();
      
      if (mounted) {
        // Tutup dialog instruksi
        Navigator.pop(context);
      }

      if (uid != null && mounted) {
        final member = await MembersRepository.instance.findByNfcUid(uid);
        if (!mounted) return;

        if (member != null) {
          setState(() {
            _wa.text = member.whatsappRaw;
            _name.text = member.name;
            if (member.address != null) {
              _address.text = member.address!;
            }
            _memberFound = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Member ditemukan: ${member.name}'),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
        } else {
          _showMemberRegistrationDialog(uid);
        }
      }
    } catch (e) {
      if (mounted) {
        if (Navigator.canPop(context)) Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error NFC: $e')),
        );
      }
    }
  }

  void _showMemberRegistrationDialog(String nfcUid) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => MemberRegistrationDialog(
        nfcUid: nfcUid,
        onMemberRegistered: (member) {
          setState(() {
            _wa.text = member.whatsappRaw;
            _name.text = member.name;
            if (member.address != null) {
              _address.text = member.address!;
            }
            _memberFound = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Member baru didaftarkan: ${member.name}'),
              backgroundColor: const Color(0xFF10B981),
            ),
          );
        },
      ),
    );
  }

  void _onQrScanned(String qrData) async {
    // Check if it's a UUID (Member ID)
    final isUuid = RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(qrData);
    
    if (isUuid) {
      final m = await MembersRepository.instance.findById(qrData);
      if (m != null && mounted) {
        setState(() {
          _wa.text = m.whatsappRaw;
          _name.text = m.name;
          _address.text = m.address ?? '';
          _memberFound = true;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Member ditemukan via QR: ${m.name}'), backgroundColor: const Color(0xFF10B981)),
        );
        Navigator.pop(context);
        return;
      }
    }

    if (mounted) {
      Navigator.pop(context);
      // Default to WhatsApp
      setState(() {
        _wa.text = qrData;
      });
      _onWaChanged();
    }
  }

  DateTime? _estimatedDoneAt() {
    final now = DateTime.now();
    switch (selectedEstimation) {
      case '30 MENIT':
        return now.add(const Duration(minutes: 30));
      case '2 JAM':
        return now.add(const Duration(hours: 2));
      case '1 HARI':
        return now.add(const Duration(days: 1));
      case 'CUSTOM':
        return now.add(const Duration(days: 1));
      default:
        return now.add(const Duration(days: 1));
    }
  }

  void _goNextStep() {
    final waDigits = PhoneUtils.normalizeDigits(_wa.text);
    if (!PhoneUtils.isValidIndonesiaLength(waDigits)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor WhatsApp tidak valid (8–15 digit).')),
      );
      return;
    }
    if (_name.text.trim().isEmpty || _device.text.trim().isEmpty || _complaint.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi nama, perangkat, dan keluhan.')),
      );
      return;
    }
    final draft = IntakeDraft(
      customerName: _name.text.trim(),
      whatsappRaw: _wa.text.trim(),
      whatsappNormalized: waDigits,
      deviceLine: _device.text.trim(),
      complaint: _complaint.text.trim(),
      deviceTypeUi: selectedDeviceType,
      estimatedDoneAt: _estimatedDoneAt(),
      memberAddress: _address.text.trim().isEmpty ? null : _address.text.trim(),
      deviceLockType: selectedLockType,
      deviceLockValue: selectedLockType != DeviceLockType.none && _lockValue.text.trim().isNotEmpty
          ? SecurityUtils.encryptLockData(_lockValue.text.trim())
          : null,
      estimatedPartsCost: _parseOptionalRupiah(_partsCost.text),
    );
    // Admin flow: form → tanda tangan konsumen → foto → simpan
    final adminChecklist = <String, dynamic>{
      'admin_intake': true,
      'intake_at': DateTime.now().toUtc().toIso8601String(),
    };
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CustomerSignatureScreen(
          role: widget.role,
          intakeDraft: draft,
          checklistPayload: adminChecklist,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
        child: Column(
          children: [
            // Progress Bar
            Container(
              height: 4,
              width: double.infinity,
              color: const Color(0xFFE2E8F0),
              child: Stack(
                children: [
                  Container(
                    height: 4,
                    width: MediaQuery.of(context).size.width * 0.5,
                    color: const Color(0xFF2563EB),
                  ),
                ],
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
                      color: const Color(0xFF2563EB),
                    ),
                  ),
                  Text(
                    'STEP 2: TTD',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF94A3B8),
                    ),
                  ),
                  Text(
                    'STEP 3: FOTO',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF94A3B8),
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
                    'Tambah Service',
                    style: GoogleFonts.inter(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Lengkapi detail perbaikan perangkat pelanggan di bawah ini.',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: const Color(0xFF64748B),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Section 1: INFORMASI KONTAK
                  _buildFormSection(
                    title: 'INFORMASI KONTAK',
                    children: [
                      _buildLabel('No WhatsApp'),
                      const SizedBox(height: 12),
                      _buildWhatsAppField(),
                      const SizedBox(height: 12),
                      _buildNfcQrButtons(),
                      const SizedBox(height: 24),
                      _buildLabel('Nama Customer'),
                      const SizedBox(height: 12),
                      _buildTextField(controller: _name, hint: 'Otomatis dari data member bila WA terdaftar'),
                      const SizedBox(height: 24),
                      _buildLabel('Alamat (tersimpan ke profil member)'),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _address,
                        hint: 'Contoh: Jl. Mawar No. 5, Bandung',
                        maxLines: 2,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Section 2: DETAIL PERANGKAT
                  _buildFormSection(
                    title: 'DETAIL PERANGKAT',
                    children: [
                      _buildLabel('Merk & Tipe HP'),
                      const SizedBox(height: 12),
                      _buildTextField(controller: _device, hint: 'Contoh: iPhone 14 Pro Max'),
                      const SizedBox(height: 24),
                      _buildLabel('Keluhan Kerusakan'),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _complaint,
                        hint: 'Jelaskan detail masalah atau gejala kerusakan...',
                        maxLines: 4,
                      ),
                      const SizedBox(height: 24),
                      _buildLabel('Jenis Kunci Perangkat'),
                      const SizedBox(height: 12),
                      _buildDeviceLockTypeSelector(),
                      const SizedBox(height: 16),
                      if (selectedLockType != DeviceLockType.none) ...[
                        _buildLabel('Nilai Kunci (${selectedLockType.labelId})'),
                        const SizedBox(height: 12),
                        _buildDeviceLockValueField(),
                        const SizedBox(height: 8),
                        Text(
                          'Data akan dienkripsi untuk keamanan',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: const Color(0xFF64748B),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      _buildLabel('Modal / sparepart (opsional, angka saja)'),
                      const SizedBox(height: 12),
                      _buildTextField(
                        controller: _partsCost,
                        hint: 'Contoh: 250000 (untuk hitung laba di detail servis)',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Section 3: JENIS HP
                  _buildFormSection(
                    title: 'JENIS HP',
                    children: [
                      Row(
                        children: [
                          Expanded(child: _buildDeviceTypeCard('Android', LucideIcons.smartphone)),
                          const SizedBox(width: 8),
                          Expanded(child: _buildDeviceTypeCard('iPhone', LucideIcons.apple)),
                          const SizedBox(width: 8),
                          Expanded(child: _buildDeviceTypeCard('Laptop', LucideIcons.monitor)),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Section 4: ESTIMASI SELESAI
                  _buildFormSection(
                    title: 'ESTIMASI SELESAI',
                    children: [
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 2.2,
                        children: [
                          _buildEstimationCard('30', 'MENIT'),
                          _buildEstimationCard('2', 'JAM'),
                          _buildEstimationCard('1', 'HARI'),
                          _buildEstimationCard(null, 'CUSTOM', icon: LucideIcons.calendar),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _goNextStep,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Lanjut ke tanda tangan',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(LucideIcons.arrowRight, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormSection({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
      ),
    );
  }

  Widget _buildWhatsAppField() {
    final found = _memberFound;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: _wa,
        keyboardType: TextInputType.phone,
        onChanged: (_) => _onWaChanged(),
        style: GoogleFonts.inter(fontSize: 15),
        decoration: InputDecoration(
          hintText: '081234567xxx',
          hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: InputBorder.none,
          suffixIcon: found == null
              ? null
              : Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: found ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: found
                          ? const Color(0xFF10B981).withOpacity(0.2)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        found ? LucideIcons.checkCircle : LucideIcons.userPlus,
                        color: found ? const Color(0xFF10B981) : const Color(0xFF64748B),
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        found ? 'MEMBER ADA' : 'MEMBER BARU',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: found ? const Color(0xFF059669) : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String hint,
    int maxLines = 1,
    TextEditingController? controller,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        style: GoogleFonts.inter(fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _buildDeviceTypeCard(String type, IconData icon) {
    bool isSelected = selectedDeviceType == type;
    return GestureDetector(
      onTap: () => setState(() => selectedDeviceType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).cardTheme.color ?? Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            if (!isSelected)
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
              size: 28,
            ),
            const SizedBox(height: 8),
            Text(
              type,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF475569),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEstimationCard(String? value, String unit, {IconData? icon}) {
    String label = value != null ? '$value $unit' : unit;
    bool isSelected = selectedEstimation == label;
    return GestureDetector(
      onTap: () => setState(() => selectedEstimation = label),
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primaryContainer : Theme.of(context).cardTheme.color ?? Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B), size: 18),
              const SizedBox(height: 4),
            ],
            if (value != null)
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF1E293B),
                ),
              ),
            Text(
              unit,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNfcQrButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _isNfcScanning ? null : _scanNfc,
            icon: _isNfcScanning 
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(LucideIcons.wifi, size: 16),
            label: Text(
              _isNfcScanning ? 'Scanning...' : 'Scan NFC',
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => QRScannerScreen(
                    onScanned: _onQrScanned,
                  ),
                ),
              );
            },
            icon: const Icon(LucideIcons.qrCode, size: 16),
            label: Text(
              'Scan QR',
              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8B5CF6),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceLockTypeSelector() {
    final lockTypes = [
      DeviceLockType.none,
      DeviceLockType.pin,
      DeviceLockType.pattern,
      DeviceLockType.password,
      DeviceLockType.fingerprint,
      DeviceLockType.faceUnlock,
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: lockTypes.map((type) {
        final isSelected = selectedLockType == type;
        final iconData = _getLockIcon(type);
        
        return FilterChip(
          selected: isSelected,
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(iconData, size: 14, color: isSelected ? Colors.white : const Color(0xFF64748B)),
              const SizedBox(width: 4),
              Text(
                type.labelId,
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : const Color(0xFF475569),
                ),
              ),
            ],
          ),
          onSelected: (selected) {
            if (selected) {
              setState(() {
                selectedLockType = type;
                _lockValue.clear();
              });
            }
          },
          backgroundColor: Colors.white,
          selectedColor: const Color(0xFF2563EB),
          checkmarkColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
              width: 1,
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildDeviceLockValueField() {
    bool isPassword = selectedLockType == DeviceLockType.password;
    bool isPin = selectedLockType == DeviceLockType.pin;
    bool isPattern = selectedLockType == DeviceLockType.pattern;
    
    if (isPattern) {
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color ?? Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Text(
                  _lockValue.text.isEmpty 
                      ? 'Gambar pola dengan mengetuk titik-titik' 
                      : 'Urutan: ${_lockValue.text.split('').join(' → ')}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2563EB),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: 220,
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 30,
                      crossAxisSpacing: 30,
                    ),
                    itemCount: 9,
                    itemBuilder: (context, index) {
                      int node = index + 1;
                      bool isSelected = _lockValue.text.contains(node.toString());
                      return GestureDetector(
                        onTap: () {
                          if (!isSelected) {
                            setState(() {
                              _lockValue.text += node.toString();
                            });
                          }
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFF1F5F9),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFCBD5E1),
                              width: 2,
                            ),
                            boxShadow: isSelected ? [
                              BoxShadow(
                                color: const Color(0xFF2563EB).withOpacity(0.3),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ] : null,
                          ),
                          child: Center(
                            child: isSelected 
                              ? Text(
                                  '${_lockValue.text.indexOf(node.toString()) + 1}',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                )
                              : Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF94A3B8),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                TextButton.icon(
                  onPressed: () => setState(() => _lockValue.clear()),
                  icon: const Icon(LucideIcons.refreshCw, size: 16),
                  label: const Text('Ulangi Pola'),
                  style: TextButton.styleFrom(foregroundColor: const Color(0xFF64748B)),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: _lockValue,
        obscureText: isPassword || isPin,
        keyboardType: isPin ? TextInputType.number : TextInputType.text,
        decoration: InputDecoration(
          hintText: _getLockHint(selectedLockType),
          hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(16),
        ),
        style: GoogleFonts.inter(fontSize: 14),
      ),
    );
  }

  IconData _getLockIcon(DeviceLockType type) {
    switch (type) {
      case DeviceLockType.none:
        return LucideIcons.unlock;
      case DeviceLockType.pin:
        return LucideIcons.hash;
      case DeviceLockType.pattern:
        return LucideIcons.grid;
      case DeviceLockType.password:
        return LucideIcons.key;
      case DeviceLockType.fingerprint:
        return LucideIcons.fingerprint;
      case DeviceLockType.faceUnlock:
        return LucideIcons.user;
    }
  }

  String _getLockHint(DeviceLockType type) {
    switch (type) {
      case DeviceLockType.pin:
        return 'Masukkan PIN (4-8 digit)';
      case DeviceLockType.pattern:
        return 'Masukkan urutan pola (contoh: 1234)';
      case DeviceLockType.password:
        return 'Masukkan password';
      case DeviceLockType.fingerprint:
        return 'Catatan: Sidik jari aktif';
      case DeviceLockType.faceUnlock:
        return 'Catatan: Face ID aktif';
      case DeviceLockType.none:
        return 'Tidak ada kunci';
    }
  }
}
