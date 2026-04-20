import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/data/service_orders_repository.dart';
import 'package:rk_cell/models/checklist_data.dart';
import 'package:rk_cell/models/intake_draft.dart';


enum ChecklistType { initial, final_ }

class TechnicianChecklistScreen extends StatefulWidget {
  final String deviceType;
  final IntakeDraft intakeDraft;
  final ChecklistType checklistType;
  final String? serviceOrderId;

  const TechnicianChecklistScreen({
    super.key,
    required this.deviceType,
    required this.intakeDraft,
    required this.checklistType,
    this.serviceOrderId,
  });

  @override
  State<TechnicianChecklistScreen> createState() => _TechnicianChecklistScreenState();
}

class _TechnicianChecklistScreenState extends State<TechnicianChecklistScreen> {
  final _notesController = TextEditingController();
  late List<ChecklistCategory> categories;
  Map<String, Set<String>> selectedItems = {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.deviceType.toLowerCase().contains('iphone')) {
      categories = ChecklistData.getIphoneChecklist();
    } else if (widget.deviceType.toLowerCase().contains('laptop')) {
      categories = ChecklistData.getLaptopChecklist();
    } else {
      categories = ChecklistData.getAndroidChecklist();
    }
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  String get _title {
    return widget.checklistType == ChecklistType.initial
        ? 'Checklist Awal Teknisi'
        : 'Checklist Akhir Teknisi';
  }

  String get _subtitle {
    return widget.checklistType == ChecklistType.initial
        ? 'Periksa kondisi perangkat sebelum perbaikan'
        : 'Periksa kondisi perangkat setelah perbaikan';
  }

  Color get _primaryColor {
    return widget.checklistType == ChecklistType.initial
        ? const Color(0xFF10B981)
        : const Color(0xFF2563EB);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardTheme.color ?? Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(LucideIcons.arrowLeft, color: _primaryColor),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _title,
          style: GoogleFonts.inter(
            color: _primaryColor,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          // Progress Bar
          Container(
            height: 4,
            width: double.infinity,
            color: const Color(0xFFE2E8F0),
            child: Container(
              height: 4,
              width: MediaQuery.of(context).size.width * 0.75,
              color: _primaryColor,
            ),
          ),
          
          // Device Info Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _primaryColor.withOpacity(0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perangkat: ${widget.intakeDraft.deviceLine}',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: _primaryColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Customer: ${widget.intakeDraft.customerName}',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),

          // Checklist Content
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categories.length + 1, // +1 for notes
              itemBuilder: (context, index) {
                if (index < categories.length) {
                  return _buildCategorySection(categories[index]);
                } else {
                  return _buildNotesSection();
                }
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ?? Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 10,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isSaving ? null : _saveChecklist,
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(
                    'Simpan Checklist',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySection(ChecklistCategory category) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _getCategoryIcon(category.title),
                  color: _primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  category.title,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: _primaryColor,
                  ),
                ),
              ],
            ),
          ),
          
          // Checklist Items
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: category.items.map((item) {
                final isSelected = selectedItems[category.title]?.contains(item) ?? false;
                return CheckboxListTile(
                  value: isSelected,
                  onChanged: (value) {
                    setState(() {
                      if (value == true) {
                        selectedItems.putIfAbsent(category.title, () => <String>{}).add(item);
                      } else {
                        selectedItems[category.title]?.remove(item);
                      }
                    });
                  },
                  title: Text(
                    item,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected ? _primaryColor : Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  activeColor: _primaryColor,
                  contentPadding: EdgeInsets.zero,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotesSection() {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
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
              Icon(LucideIcons.fileText, color: _primaryColor, size: 20),
              const SizedBox(width: 8),
              Text(
                'Catatan Teknisi',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: _primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _notesController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: widget.checklistType == ChecklistType.initial
                  ? 'Catat temuan awal, kerusakan tambahan, atau hal yang perlu diperhatikan...'
                  : 'Catat hasil akhir, kualitas pekerjaan, atau catatan penting...',
              hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: _primaryColor),
              ),
              contentPadding: const EdgeInsets.all(12),
            ),
            style: GoogleFonts.inter(fontSize: 13),
          ),
        ],
      ),
    );
  }


  IconData _getCategoryIcon(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'body & frame':
        return LucideIcons.smartphone;
      case 'layar':
        return LucideIcons.monitor;
      case 'kamera':
        return LucideIcons.camera;
      case 'audio':
        return LucideIcons.volume2;
      case 'koneksi':
        return LucideIcons.wifi;
      case 'daya':
        return LucideIcons.battery;
      case 'software':
        return LucideIcons.cpu;
      case 'lainnya':
        return LucideIcons.moreHorizontal;
      default:
        return LucideIcons.circle;
    }
  }

  Future<void> _saveChecklist() async {
    setState(() => _isSaving = true);

    try {
      // Prepare checklist data
      final checklistData = <String, dynamic>{
        'type': widget.checklistType.name,
        'categories': selectedItems.map((k, v) => MapEntry(k, v.toList())),
        'notes': _notesController.text.trim(),
        'completed_at': DateTime.now().toUtc().toIso8601String(),
        'device_type': widget.deviceType,
      };

      // Save to Supabase
      if (widget.serviceOrderId != null) {
        await ServiceOrdersRepository.instance.updateChecklist(
          widget.serviceOrderId!,
          checklistData,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.checklistType == ChecklistType.initial ? 'Checklist awal' : 'Checklist akhir'} berhasil disimpan'),
          backgroundColor: _primaryColor,
        ),
      );

      Navigator.pop(context, checklistData);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => _isSaving = false);
    }
  }
}
