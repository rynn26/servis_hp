import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/core/utils/phone_utils.dart';
import 'package:rk_cell/data/members_repository.dart';
import 'package:rk_cell/models/member_model.dart';

class MemberRegistrationDialog extends StatefulWidget {
  final String nfcUid;
  final Function(MemberModel) onMemberRegistered;

  const MemberRegistrationDialog({
    super.key,
    required this.nfcUid,
    required this.onMemberRegistered,
  });

  @override
  State<MemberRegistrationDialog> createState() => _MemberRegistrationDialogState();
}

class _MemberRegistrationDialogState extends State<MemberRegistrationDialog> {
  final _nameController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _addressController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _whatsappController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Menghitung padding bawah agar tidak tertutup keyboard
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      clipBehavior: Clip.antiAlias,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.only(bottom: bottomPadding),
        constraints: const BoxConstraints(maxWidth: 400),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Ringkas
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      LucideIcons.userPlus,
                      color: Color(0xFF10B981),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Registrasi Member',
                          style: GoogleFonts.inter(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E293B),
                          ),
                        ),
                        Text(
                          'Lengkapi data untuk KTP NFC',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(LucideIcons.x, size: 18, color: Color(0xFF64748B)),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // NFC UID Info - Lebih kecil
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.creditCard, color: Color(0xFF64748B), size: 14),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'UID: ${widget.nfcUid}',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          color: const Color(0xFF475569),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Form Fields
              _buildLabel('Nama Lengkap'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _nameController,
                hint: 'Contoh: Budi Santoso',
                prefixIcon: LucideIcons.user,
              ),
              const SizedBox(height: 12),

              _buildLabel('Nomor WhatsApp'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _whatsappController,
                hint: 'Contoh: 08123456789',
                prefixIcon: LucideIcons.smartphone,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),

              _buildLabel('Alamat'),
              const SizedBox(height: 6),
              _buildTextField(
                controller: _addressController,
                hint: 'Contoh: Jl. Merdeka No. 123, Bandung',
                prefixIcon: LucideIcons.mapPin,
                maxLines: 2,
              ),
              const SizedBox(height: 20),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      child: Text(
                        'Batal',
                        style: GoogleFonts.inter(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _saveMember,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Simpan Member',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF374151),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.inter(
          fontSize: 13,
          color: const Color(0xFF94A3B8),
        ),
        prefixIcon: Icon(prefixIcon, color: const Color(0xFF64748B), size: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF10B981)),
        ),
        contentPadding: const EdgeInsets.all(12),
      ),
      style: GoogleFonts.inter(fontSize: 13),
    );
  }

  Future<void> _saveMember() async {
    final name = _nameController.text.trim();
    final whatsapp = _whatsappController.text.trim();
    final address = _addressController.text.trim();

    if (name.isEmpty) {
      _showError('Nama harus diisi');
      return;
    }

    if (whatsapp.isEmpty) {
      _showError('Nomor WhatsApp harus diisi');
      return;
    }

    final digits = PhoneUtils.normalizeDigits(whatsapp);
    if (!PhoneUtils.isValidIndonesiaLength(digits)) {
      _showError('Nomor WhatsApp tidak valid (8-15 digit)');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final member = await MembersRepository.instance.upsertByWhatsapp(
        name: name,
        whatsappRaw: whatsapp,
        whatsappNormalized: digits,
        address: address.isEmpty ? null : address,
      );

      // Update NFC UID for existing member
      if (member.nfcUid != widget.nfcUid) {
        await MembersRepository.instance.updateMember(
          id: member.id,
          nfcUid: widget.nfcUid,
        );
        final updatedMember = MemberModel(
          id: member.id,
          name: member.name,
          whatsappRaw: member.whatsappRaw,
          whatsappNormalized: member.whatsappNormalized,
          address: member.address,
          qrToken: member.qrToken,
          nfcUid: widget.nfcUid,
        );
        widget.onMemberRegistered(updatedMember);
      } else {
        widget.onMemberRegistered(member);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Member berhasil didaftarkan: ${member.name}'),
            backgroundColor: const Color(0xFF10B981),
          ),
        );
      }
    } catch (e) {
      _showError('Gagal menyimpan member: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }
}
