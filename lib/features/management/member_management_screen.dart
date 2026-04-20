import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/core/supabase/supabase_bootstrap.dart';
import 'package:rk_cell/core/utils/phone_utils.dart';
import 'package:rk_cell/data/members_repository.dart';
import 'package:rk_cell/features/member/member_list_screen.dart';
import 'package:rk_cell/models/member_model.dart';
import 'package:rk_cell/features/service/search_service_screen.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:rk_cell/core/theme/theme_manager.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MemberManagementScreen extends StatefulWidget {
  final String role;
  const MemberManagementScreen({super.key, this.role = 'Admin'});

  @override
  State<MemberManagementScreen> createState() => _MemberManagementScreenState();
}

class _MemberManagementScreenState extends State<MemberManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<MemberModel> _members = [];
  int _totalServiceCount = 0;
  int _newMembersToday = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!SupabaseBootstrap.isReady) {
      setState(() => _loading = false);
      return;
    }
    try {
      final list = await MembersRepository.instance.listMembers(limit: 200);
      
      // Fetch total service count
      final serviceRes = await Supabase.instance.client
          .from('service_orders')
          .select('id');
      final totalServices = (serviceRes as List).length;

      // Count new members today
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
      final newMembersRes = await Supabase.instance.client
          .from('members')
          .select('id')
          .gte('created_at', startOfDay);
      
      if (mounted) setState(() {
        _members = list;
        _totalServiceCount = totalServices;
        _newMembersToday = (newMembersRes as List).length;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<MemberModel> get _filtered {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _members;
    return _members
        .where((m) =>
            m.name.toLowerCase().contains(q) ||
            m.whatsappRaw.toLowerCase().contains(q) ||
            m.whatsappNormalized.contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardTheme.color ?? Colors.white,
        elevation: 0,
        title: Text(
          'Manajemen Member',
          style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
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
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const MemberListScreen()),
            ),
            icon: const Icon(LucideIcons.users, color: Color(0xFF10B981)),
            tooltip: 'Daftar Member',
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
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            Text(
              'MANAJEMEN PELANGGAN',
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFF2563EB), letterSpacing: 1),
            ),
            const SizedBox(height: 8),
            Text(
              'Daftar Member',
              style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
            ),
            const SizedBox(height: 24),

            // Stats Row
            Row(
              children: [
                Expanded(child: _buildStatCard('Total Member', '${_members.length}', LucideIcons.users, const Color(0xFF2563EB))),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Member Baru', '$_newMembersToday', LucideIcons.userPlus, const Color(0xFF10B981))),
                const SizedBox(width: 12),
                Expanded(child: _buildStatCard('Total Service', '$_totalServiceCount', LucideIcons.wrench, const Color(0xFFF59E0B))),
              ],
            ),
            const SizedBox(height: 24),

            // Search
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color ?? Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: GoogleFonts.inter(fontSize: 14),
                decoration: InputDecoration(
                  hintText: 'Cari nama atau nomor WA...',
                  hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 14),
                  prefixIcon: const Icon(LucideIcons.search, color: Color(0xFF94A3B8)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                ),
              ),
            ),
            const SizedBox(height: 24),

            if (_loading)
              const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
            else
              ..._filtered.map((member) => _buildMemberCard(member, context)),
            const SizedBox(height: 24),

            // Add Member Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: OutlinedButton.icon(
                onPressed: () => _showAddMemberDialog(context),
                icon: const Icon(LucideIcons.userPlus, size: 20),
                label: Text('Tambah Member Baru', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2563EB),
                  side: const BorderSide(color: Color(0xFF2563EB), width: 2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(value, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: color.withOpacity(0.7))),
        ],
      ),
    );
  }

  Widget _buildMemberCard(MemberModel member, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor, width: 2),
        boxShadow: [
          BoxShadow(color: const Color(0xFF0F172A).withOpacity(0.04), blurRadius: 16, offset: const Offset(0, 4)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () {
            // Can be expanded later for details
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
          // Avatar
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [const Color(0xFF2563EB).withOpacity(0.8), const Color(0xFF3B82F6)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                member.name.isNotEmpty ? member.name.substring(0, 1).toUpperCase() : '?',
                style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.name, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
                const SizedBox(height: 4),
                Text(member.whatsappRaw, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF64748B))),
                const SizedBox(height: 4),
                Text('QR: ${member.qrToken?.substring(0, 8) ?? '—'}…',
                    style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8))),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(LucideIcons.moreVertical, color: Color(0xFF94A3B8), size: 20),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            onSelected: (value) async {
              if (value == 'riwayat') {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => SearchServiceScreen(role: widget.role, initialQuery: member.whatsappNormalized)),
                );
              } else if (value == 'edit') {
                _showAddMemberDialog(context, existingMember: member);
              } else if (value == 'wa') {
                String waNum = member.whatsappNormalized;
                if (waNum.startsWith('0')) {
                  waNum = '62${waNum.substring(1)}';
                }
                final url = Uri.parse('https://wa.me/$waNum');
                try {
                  await launchUrl(url, mode: LaunchMode.externalApplication);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal membuka WhatsApp: $e')));
                  }
                }
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'riwayat',
                child: Row(
                  children: [
                    const Icon(LucideIcons.history, size: 16, color: Color(0xFF64748B)),
                    const SizedBox(width: 8),
                    Text('Riwayat Service', style: GoogleFonts.inter(fontSize: 13)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    const Icon(LucideIcons.edit, size: 16, color: Color(0xFF64748B)),
                    const SizedBox(width: 8),
                    Text('Edit Data', style: GoogleFonts.inter(fontSize: 13)),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'wa',
                child: Row(
                  children: [
                    const Icon(LucideIcons.messageCircle, size: 16, color: Color(0xFF16A34A)),
                    const SizedBox(width: 8),
                    Text('WhatsApp', style: GoogleFonts.inter(fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF94A3B8), size: 20),
      labelStyle: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6), fontSize: 14),
      filled: true,
      fillColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    );
  }

  void _showAddMemberDialog(BuildContext context, {MemberModel? existingMember}) {
    final nameC = TextEditingController(text: existingMember?.name ?? '');
    final waC = TextEditingController(text: existingMember?.whatsappRaw ?? '');
    final addrC = TextEditingController(text: existingMember?.address ?? '');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: EdgeInsets.only(
          left: 32,
          right: 32,
          top: 32,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 32,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ?? Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(existingMember == null ? 'Tambah Member Baru' : 'Edit Data Member', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: 8),
            Text('Lengkapi data pelanggan untuk pendaftaran.', style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B))),
            const SizedBox(height: 32),
            TextField(
              controller: nameC,
              textCapitalization: TextCapitalization.words,
              style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B)),
              decoration: _inputDecoration('Nama Lengkap', LucideIcons.user),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: waC,
              keyboardType: TextInputType.phone,
              style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF1E293B)),
              decoration: _inputDecoration('Nomor WhatsApp', LucideIcons.phone),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: addrC,
              maxLines: 2,
              style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: Theme.of(context).colorScheme.onSurface),
              decoration: _inputDecoration('Alamat (Opsional)', LucideIcons.mapPin),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () async {
                  final norm = PhoneUtils.normalizeDigits(waC.text);
                  if (nameC.text.trim().isEmpty || !PhoneUtils.isValidIndonesiaLength(norm)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Nama dan WA valid wajib diisi.')),
                    );
                    return;
                  }
                  try {
                    await MembersRepository.instance.upsertByWhatsapp(
                      name: nameC.text.trim(),
                      whatsappRaw: waC.text.trim(),
                      whatsappNormalized: norm,
                      address: addrC.text.trim().isEmpty ? null : addrC.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Member disimpan')));
                      _load();
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(existingMember == null ? 'Simpan Member' : 'Perbarui Member', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
