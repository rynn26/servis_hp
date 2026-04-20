import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/core/supabase/supabase_bootstrap.dart';
import 'package:rk_cell/data/service_orders_repository.dart';
import 'package:rk_cell/models/checklist_data.dart';
import 'package:rk_cell/models/service_status.dart';

class PostRepairChecklistScreen extends StatefulWidget {
  final String orderId;
  final String role;
  final String deviceType;
  final String? ticketLabel;

  const PostRepairChecklistScreen({
    super.key,
    required this.orderId,
    required this.role,
    this.deviceType = 'Android',
    this.ticketLabel,
  });

  @override
  State<PostRepairChecklistScreen> createState() => _PostRepairChecklistScreenState();
}

class _PostRepairChecklistScreenState extends State<PostRepairChecklistScreen> {
  late List<ChecklistCategory> qcCategories;
  Map<String, Set<String>> completedChecks = {};
  final TextEditingController _qcNote = TextEditingController();
  bool _saving = false;
  String _selectedWarranty = '7 HARI';
  final List<String> _warrantyOptions = [
    'TANPA GARANSI',
    '3 HARI',
    '7 HARI',
    '14 HARI',
    '30 HARI',
    '90 HARI',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.deviceType == 'Android') {
      qcCategories = ChecklistData.getAndroidQC();
    } else if (widget.deviceType == 'iPhone') {
      qcCategories = ChecklistData.getIphoneQC();
    } else {
      qcCategories = ChecklistData.getLaptopQC();
    }
    _loadExistingNote();
  }

  Future<void> _loadExistingNote() async {
    if (!SupabaseBootstrap.isReady) return;
    final o = await ServiceOrdersRepository.instance.getById(widget.orderId);
    if (!mounted || o == null) return;
    final note = o.repairSummary;
    if (note != null && note.isNotEmpty) {
      _qcNote.text = note;
    }
  }

  @override
  void dispose() {
    _qcNote.dispose();
    super.dispose();
  }

  Future<void> _confirmComplete() async {
    final totalItems = qcCategories.fold<int>(0, (sum, cat) => sum + cat.items.length);
    final completedCount = completedChecks.values.fold<int>(0, (sum, items) => sum + items.length);
    if (completedCount < totalItems || totalItems == 0) return;

    final qcPayload = <String, dynamic>{
      for (final e in completedChecks.entries) e.key: e.value.toList(),
    };
    final checklistJson = <String, dynamic>{
      'qc': qcPayload,
      'qc_note': _qcNote.text.trim(),
      'device_type': widget.deviceType,
      'completed_at': DateTime.now().toUtc().toIso8601String(),
    };

    setState(() => _saving = true);
    try {
      await ServiceOrdersRepository.instance.updateOrder(widget.orderId, {
        'final_checklist': checklistJson,
        'final_completed_at': DateTime.now().toUtc().toIso8601String(),
        'status': ServiceStatus.completed.dbValue,
        'warranty_terms': _selectedWarranty,
        if (_qcNote.text.trim().isNotEmpty) 'repair_summary': _qcNote.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Servis ditandai selesai. Admin melihat status di dashboard & pencarian.')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    int totalItems = qcCategories.fold(0, (sum, cat) => sum + cat.items.length);
    int completedCount = completedChecks.values.fold(0, (sum, items) => sum + items.length);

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
          'QC & Checklist Akhir',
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
              'QUALITY CONTROL',
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFF2563EB), letterSpacing: 1),
            ),
            const SizedBox(height: 8),
            Text(
              'Validasi Perbaikan',
              style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFF1E293B)),
            ),
            Text(
              widget.ticketLabel != null
                  ? 'Tiket ${widget.ticketLabel} — pastikan semua standar ${widget.deviceType} terpenuhi sebelum selesai.'
                  : 'Pastikan semua standar kualitas ${widget.deviceType} sudah terpenuhi.',
              style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF64748B), fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 24),

            // Progress Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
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
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Status QC',
                            style: GoogleFonts.inter(color: Colors.white.withOpacity(0.8), fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$completedCount / $totalItems Selesai',
                            style: GoogleFonts.inter(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(LucideIcons.shieldCheck, color: Colors.white, size: 24),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: totalItems > 0 ? completedCount / totalItems : 0,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 8,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // QC Categories
            ...qcCategories.map((category) => _buildQCCategoryRow(category)),
            const SizedBox(height: 32),

            // Technician Note
            _buildNoteSection(),
            const SizedBox(height: 24),

            // Warranty Selection
            _buildWarrantySection(),
            const SizedBox(height: 32),

            // Action Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: !_saving && completedCount == totalItems && totalItems > 0 ? _confirmComplete : null,
                icon: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(LucideIcons.checkCircle, size: 20),
                label: Text('Konfirmasi & Selesaikan', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  foregroundColor: Colors.white,
                  elevation: 8,
                  shadowColor: const Color(0xFF059669).withOpacity(0.4),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  disabledBackgroundColor: const Color(0xFFE2E8F0),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildQCCategoryRow(ChecklistCategory category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0),
          child: Row(
            children: [
              Icon(category.icon, size: 16, color: const Color(0xFF64748B)),
              const SizedBox(width: 8),
              Text(
                category.title.toUpperCase(),
                style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w800, color: const Color(0xFF64748B), letterSpacing: 1),
              ),
            ],
          ),
        ),
        ...category.items.map((item) => _buildQCItem(category.title, item)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildQCItem(String categoryTitle, String itemLabel) {
    bool isDone = completedChecks.containsKey(categoryTitle) && completedChecks[categoryTitle]!.contains(itemLabel);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (!completedChecks.containsKey(categoryTitle)) {
            completedChecks[categoryTitle] = {};
          }
          if (isDone) {
            completedChecks[categoryTitle]!.remove(itemLabel);
          } else {
            completedChecks[categoryTitle]!.add(itemLabel);
          }
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: isDone ? const Color(0xFFF0FDF4) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDone ? const Color(0xFF16A34A).withOpacity(0.3) : const Color(0xFFE2E8F0),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                itemLabel,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: isDone ? FontWeight.w700 : FontWeight.w600,
                  color: isDone ? const Color(0xFF166534) : const Color(0xFF1E293B),
                ),
              ),
            ),
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: isDone ? const Color(0xFF16A34A) : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isDone ? const Color(0xFF16A34A) : const Color(0xFFCBD5E1),
                  width: 2,
                ),
              ),
              child: isDone
                  ? const Center(child: Icon(Icons.check, size: 16, color: Colors.white))
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoteSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.messageSquare, color: Color(0xFF2563EB), size: 20),
              const SizedBox(width: 12),
              Text('Catatan Tambahan', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B))),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _qcNote,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Masukkan catatan QC jika ada...',
              hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 13),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarrantySection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.shieldCheck, color: Color(0xFF059669), size: 20),
              const SizedBox(width: 12),
              Text('Garansi Perbaikan', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B))),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _warrantyOptions.map((opt) {
              bool isSelected = _selectedWarranty == opt;
              return GestureDetector(
                onTap: () => setState(() => _selectedWarranty = opt),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFF059669) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected ? const Color(0xFF059669) : Colors.transparent,
                    ),
                  ),
                  child: Text(
                    opt,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                      color: isSelected ? Colors.white : const Color(0xFF475569),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
