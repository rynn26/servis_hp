import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/features/documentation/photo_documentation_screen.dart';
import 'package:rk_cell/models/checklist_data.dart';
import 'package:rk_cell/models/intake_draft.dart';

class ChecklistScreen extends StatefulWidget {
  final String deviceType;
  final String role;
  final IntakeDraft intakeDraft;

  const ChecklistScreen({
    super.key,
    required this.deviceType,
    required this.role,
    required this.intakeDraft,
  });

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  late List<ChecklistCategory> categories;
  Map<String, Set<String>> selectedItems = {};

  @override
  void initState() {
    super.initState();
    if (widget.deviceType == 'Android') {
      categories = ChecklistData.getAndroidChecklist();
    } else if (widget.deviceType == 'iPhone') {
      categories = ChecklistData.getIphoneChecklist();
    } else {
      categories = ChecklistData.getLaptopChecklist();
    }
  }

  @override
  void dispose() {
    super.dispose();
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
          'RK CELL Checklist',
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
            // Progress Bar (Step 2)
            Container(
              height: 4,
              width: double.infinity,
              color: const Color(0xFF2563EB).withOpacity(0.1),
              child: Stack(
                children: [
                  Container(
                    height: 4,
                    width: MediaQuery.of(context).size.width * 0.75,
                    color: const Color(0xFF2563EB),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDBEAFE),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'STEP 02/03',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF1E40AF),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: widget.deviceType == 'Android'
                              ? const Color(0xFFDCFCE7)
                              : widget.deviceType == 'iPhone'
                                  ? const Color(0xFFFFEDD5)
                                  : const Color(0xFFDBEAFE),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              widget.deviceType == 'Android'
                                  ? LucideIcons.smartphone
                                  : widget.deviceType == 'iPhone'
                                      ? LucideIcons.apple
                                      : LucideIcons.monitor,
                              size: 10,
                              color: widget.deviceType == 'Android'
                                  ? const Color(0xFF166534)
                                  : widget.deviceType == 'iPhone'
                                      ? const Color(0xFF9A3412)
                                      : const Color(0xFF1E40AF),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.deviceType.toUpperCase(),
                              style: GoogleFonts.inter(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: widget.deviceType == 'Android'
                                    ? const Color(0xFF166534)
                                    : widget.deviceType == 'iPhone'
                                        ? const Color(0xFF9A3412)
                                        : const Color(0xFF1E40AF),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Ceklis Kondisi Awal',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Verifikasi kondisi perangkat sebelum perbaikan dilakukan.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFF64748B),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Categorized Checklist
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final category = categories[index];
                      return _buildCategorySection(category);
                    },
                  ),

                  const SizedBox(height: 32),

                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        final cats = <String, dynamic>{};
                        selectedItems.forEach((k, v) {
                          cats[k] = v.toList();
                        });
                        final payload = <String, dynamic>{'categories': cats};
                        if (!context.mounted) return;
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => PhotoDocumentationScreen(
                              role: widget.role,
                              intakeDraft: widget.intakeDraft,
                              checklistPayload: payload,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        elevation: 8,
                        shadowColor: const Color(0xFF2563EB).withOpacity(0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Simpan & Lanjut Foto',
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
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(ChecklistCategory category) {
    bool hasSelected = selectedItems.containsKey(category.title) && selectedItems[category.title]!.isNotEmpty;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: hasSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              category.icon,
              color: hasSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
              size: 20,
            ),
          ),
          title: Text(
            category.title,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          subtitle: hasSelected
              ? Text(
                  '${selectedItems[category.title]!.length} item dipilih',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF2563EB),
                  ),
                )
              : Text(
                  '${category.items.length} item untuk dicek',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: category.items.map((item) => _buildCheckItem(category.title, item)).toList(),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckItem(String categoryTitle, String itemLabel) {
    bool isSelected = selectedItems.containsKey(categoryTitle) && selectedItems[categoryTitle]!.contains(itemLabel);

    return GestureDetector(
      onTap: () {
        setState(() {
          if (!selectedItems.containsKey(categoryTitle)) {
            selectedItems[categoryTitle] = {};
          }
          if (isSelected) {
            selectedItems[categoryTitle]!.remove(itemLabel);
          } else {
            selectedItems[categoryTitle]!.add(itemLabel);
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              const Icon(Icons.check, color: Colors.white, size: 14),
              const SizedBox(width: 6),
            ],
            Text(
              itemLabel,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF475569),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
