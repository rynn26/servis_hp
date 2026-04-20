import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/core/supabase/supabase_bootstrap.dart';
import 'package:rk_cell/data/service_orders_repository.dart';
import 'package:rk_cell/features/service/service_detail_screen.dart';
import 'package:rk_cell/models/service_order_model.dart';
import 'package:rk_cell/models/service_status.dart';
import 'package:rk_cell/features/receipt/digital_receipt_screen.dart';

class PickupScreen extends StatefulWidget {
  final String role;
  const PickupScreen({super.key, this.role = 'Admin'});

  @override
  State<PickupScreen> createState() => _PickupScreenState();
}

class _PickupScreenState extends State<PickupScreen> {
  final TextEditingController _searchController = TextEditingController();
  String searchMode = 'nama';
  List<ServiceOrderModel> _orders = [];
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
    setState(() => _loading = true);
    try {
      final all = await ServiceOrdersRepository.instance.listRecent(limit: 100);
      final done = all.where((o) => o.status == ServiceStatus.completed && o.finalReceiptPrintedAt == null).toList();
      if (mounted) setState(() {
        _orders = done;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<ServiceOrderModel> get _filtered {
    final q = _searchController.text.trim().toLowerCase();
    if (q.isEmpty) return _orders;
    return _orders.where((o) {
      if (searchMode == 'nama') {
        return (o.memberName ?? '').toLowerCase().contains(q);
      }
      if (searchMode == 'wa') {
        return (o.memberWhatsappRaw ?? '').toLowerCase().contains(q);
      }
      return o.ticketNumber.toLowerCase().contains(q);
    }).toList();
  }

  IconData _iconFor(ServiceOrderModel o) {
    final line = o.deviceLine.toLowerCase();
    if (line.contains('mac') || line.contains('laptop')) return LucideIcons.laptop;
    if (line.contains('ipad') || line.contains('tablet')) return LucideIcons.tablet;
    return LucideIcons.smartphone;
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
          'Pengambilan HP',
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
              'VALIDASI PENGAMBILAN',
              style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFF2563EB), letterSpacing: 1),
            ),
            const SizedBox(height: 8),
            Text(
              'Cari & Serahkan',
              style: GoogleFonts.inter(fontSize: 28, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface),
            ),
            const SizedBox(height: 24),

            // Quick Action Row
            Row(
              children: [
                Expanded(child: _buildQuickAction(LucideIcons.scan, 'Scan QR', const Color(0xFF2563EB))),
                const SizedBox(width: 12),
                Expanded(child: _buildQuickAction(LucideIcons.wifi, 'Tap NFC', const Color(0xFF7C3AED))),
              ],
            ),
            const SizedBox(height: 24),

            // Search Modes
            Row(
              children: [
                _buildSearchTab('Nama', 'nama'),
                _buildSearchTab('No. WA', 'wa'),
                _buildSearchTab('No. Nota', 'nota'),
              ],
            ),
            const SizedBox(height: 16),

            // Search Field
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color ?? Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: GoogleFonts.inter(fontSize: 14),
                decoration: InputDecoration(
                  hintText: searchMode == 'nama'
                      ? 'Cari nama pelanggan...'
                      : searchMode == 'wa'
                          ? 'Cari nomor WhatsApp...'
                          : 'Cari nomor nota...',
                  hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 14),
                  prefixIcon: const Icon(LucideIcons.search, color: Color(0xFF94A3B8)),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Ready for Pickup List
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SIAP DIAMBIL',
                  style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w800, color: const Color(0xFF64748B), letterSpacing: 1),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_filtered.length} unit',
                    style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF16A34A)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_loading)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (_filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Tidak ada HP selesai. Selesaikan service di menu detail.',
                  style: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
                ),
              )
            else
              ..._filtered.map((o) => _buildPickupCard(context, o)),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickAction(IconData icon, String label, Color color) {
    return GestureDetector(
      onTap: label == 'Scan QR' ? _scanQr : _scanNfc,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(label, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchTab(String label, String mode) {
    bool isActive = searchMode == mode;
    return GestureDetector(
      onTap: () => setState(() => searchMode = mode),
      child: Container(
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: isActive ? Colors.white : const Color(0xFF475569)),
        ),
      ),
    );
  }

  Widget _buildPickupCard(BuildContext context, ServiceOrderModel o) {
    final device = o.deviceLine;
    final customer = o.memberName ?? '—';
    final phone = o.memberWhatsappRaw ?? '—';
    final invoice = o.ticketNumber;
    final date = o.createdAt != null
        ? '${o.createdAt!.day}/${o.createdAt!.month}/${o.createdAt!.year}'
        : '—';
    final icon = _iconFor(o);
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color ?? Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: const Color(0xFF16A34A), size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(device, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.onSurface)),
                      const SizedBox(height: 2),
                      Text(customer, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B), fontWeight: FontWeight.w500)),
                      const SizedBox(height: 2),
                      Text(phone, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF94A3B8))),
                      const SizedBox(height: 2),
                      Text('Masuk: $date', style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFCBD5E1))),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'SELESAI',
                    style: GoogleFonts.inter(fontSize: 9, fontWeight: FontWeight.w900, color: const Color(0xFF16A34A)),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(LucideIcons.fileText, size: 12, color: Color(0xFF94A3B8)),
                    const SizedBox(width: 4),
                    Text(invoice, style: GoogleFonts.inter(fontSize: 10, color: const Color(0xFF94A3B8))),
                  ],
                ),
                Row(
                  children: [
                    SizedBox(
                      height: 32,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ServiceDetailScreen(role: widget.role, orderId: o.id),
                            ),
                          );
                        },
                        child: Text('Detail', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF2563EB))),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      height: 32,
                      child: ElevatedButton(
                        onPressed: () {
                          _showPickupConfirmation(context, customer, device, o.id);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF16A34A),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text('Serahkan', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPickupConfirmation(BuildContext context, String customer, String device, String orderId) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ?? Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 48, height: 4,
              decoration: BoxDecoration(color: const Color(0xFFE2E8F0), borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFF0FDF4),
                shape: BoxShape.circle,
              ),
              child: const Icon(LucideIcons.checkCircle, color: Color(0xFF16A34A), size: 40),
            ),
            const SizedBox(height: 24),
            Text('Konfirmasi Pengambilan', style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.onSurface)),
            const SizedBox(height: 12),
            Text(
              '$customer akan mengambil $device. Pastikan perangkat sudah diperiksa bersama pelanggan.',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF64748B), height: 1.5),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF64748B),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Batal', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        try {
                          await ServiceOrdersRepository.instance.updateOrder(orderId, {
                            'final_receipt_printed_at': DateTime.now().toUtc().toIso8601String(),
                          });
                        } catch (_) {}
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Pengambilan dicatat. Menyiapkan nota digital...')),
                          );
                          // Navigate to digital receipt after a short delay
                          Future.delayed(const Duration(milliseconds: 500), () {
                            if (context.mounted) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DigitalReceiptScreen(orderId: orderId),
                                ),
                              ).then((_) {
                                if (mounted) _load();
                              });
                            }
                          });
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text('Serahkan', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  void _scanQr() {
    // Navigate to QR Scanner and filter orders
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur Scan QR segera hadir')),
    );
  }

  void _scanNfc() {
    // Start NFC session and filter orders
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fitur Tap NFC segera hadir')),
    );
  }
}
