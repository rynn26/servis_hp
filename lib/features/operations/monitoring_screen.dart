import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:rk_cell/core/config/app_config.dart';
import 'package:rk_cell/core/supabase/supabase_bootstrap.dart';
import 'package:rk_cell/data/monitoring_repository.dart';
import 'package:rk_cell/models/queue_display_row.dart';
import 'package:rk_cell/models/service_status.dart';

class MonitoringScreen extends StatefulWidget {
  final bool standalone;
  final String role;
  const MonitoringScreen({super.key, this.standalone = true, this.role = 'Monitor'});

  @override
  State<MonitoringScreen> createState() => _MonitoringScreenState();
}

class _MonitoringScreenState extends State<MonitoringScreen> {
  late final Timer _timer;
  String _currentTime = '';
  bool _isDarkMode = true;
  List<QueueDisplayRow> _rows = QueueDisplayRow.demoBoard();
  StreamSubscription<List<QueueDisplayRow>>? _queueSub;
  bool _queueLoadFailed = false;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateTime());
    _queueSub = MonitoringRepository.instance.watchBoard().listen(
      (rows) => setState(() {
        _rows = rows;
        _queueLoadFailed = false;
      }),
      onError: (_) => setState(() {
        _rows = QueueDisplayRow.demoBoard();
        _queueLoadFailed = true;
      }),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _queueSub?.cancel();
    super.dispose();
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
    });
  }

  static List<QueueDisplayRow> _laneAntrian(List<QueueDisplayRow> all) {
    return all
        .where((r) =>
            r.status == ServiceStatus.waiting || r.status == ServiceStatus.diagnosis)
        .toList();
  }

  static List<QueueDisplayRow> _laneProses(List<QueueDisplayRow> all) {
    return all
        .where((r) =>
            r.status == ServiceStatus.inProgress ||
            r.status == ServiceStatus.pending ||
            r.status == ServiceStatus.awaitingConfirmation)
        .toList();
  }

  static List<QueueDisplayRow> _laneSelesai(List<QueueDisplayRow> all) {
    return all.where((r) => r.status == ServiceStatus.completed).toList();
  }

  String _headerDateLabel() {
    final d = DateTime.now();
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MEI', 'JUN', 'JUL', 'AGU', 'SEP', 'OKT', 'NOV', 'DES',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  String _fmtClock(DateTime d) {
    return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final Color bgColor = _isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9);
    final Color headerColor = _isDarkMode ? const Color(0xFF1E293B) : Colors.white;
    final Color titleColor = _isDarkMode ? Colors.white : const Color(0xFF1E293B);
    final Color subTitleColor = _isDarkMode ? const Color(0xFF64748B) : const Color(0xFF94A3B8);

    final antrian = _laneAntrian(_rows);
    final proses = _laneProses(_rows);
    final selesai = _laneSelesai(_rows);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: widget.standalone
          ? null
          : AppBar(
              backgroundColor: headerColor,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(LucideIcons.arrowLeft, color: Color(0xFF2563EB)),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                'Monitoring Antrean',
                style: GoogleFonts.inter(
                  color: const Color(0xFF2563EB),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth > 900;
          return Column(
            children: [
              _buildHeader(isDesktop, headerColor, titleColor, subTitleColor),
              Expanded(
                child: isDesktop
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildColumn(
                            'ANTREAN',
                            antrian,
                            const Color(0xFF3B82F6),
                            true,
                            titleColor,
                            subTitleColor,
                          ),
                          _buildColumn(
                            'PROSES',
                            proses,
                            const Color(0xFFEAB308),
                            false,
                            titleColor,
                            subTitleColor,
                          ),
                          _buildColumn(
                            'SELESAI',
                            selesai,
                            const Color(0xFF10B981),
                            false,
                            titleColor,
                            subTitleColor,
                          ),
                        ],
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildColumn(
                              'ANTREAN',
                              antrian,
                              const Color(0xFF3B82F6),
                              true,
                              titleColor,
                              subTitleColor,
                              isMobile: true,
                            ),
                            const SizedBox(height: 16),
                            _buildColumn(
                              'PROSES',
                              proses,
                              const Color(0xFFEAB308),
                              false,
                              titleColor,
                              subTitleColor,
                              isMobile: true,
                            ),
                            const SizedBox(height: 16),
                            _buildColumn(
                              'SELESAI',
                              selesai,
                              const Color(0xFF10B981),
                              false,
                              titleColor,
                              subTitleColor,
                              isMobile: true,
                            ),
                          ],
                        ),
                      ),
              ),
              _buildFooter(bgColor, subTitleColor),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(bool isDesktop, Color headerColor, Color titleColor, Color subTitleColor) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: isDesktop ? 60 : 24, vertical: 32),
      decoration: BoxDecoration(
        color: headerColor,
        boxShadow: !_isDarkMode
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
        border: Border(
          bottom: BorderSide(
            color: _isDarkMode ? Colors.white.withOpacity(0.05) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(LucideIcons.monitor, color: Colors.white, size: 32),
                ),
                SizedBox(width: isDesktop ? 24 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'RK CELL SERVICE',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: isDesktop ? 28 : 16,
                          fontWeight: FontWeight.w900,
                          color: titleColor,
                          letterSpacing: isDesktop ? 2 : 1,
                        ),
                      ),
                      Text(
                        'LIVE MONITORING DASHBOARD',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: isDesktop ? 12 : 9,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2563EB),
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isDesktop)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _currentTime,
                      style: GoogleFonts.orbitron(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: titleColor,
                      ),
                    ),
                    Text(
                      _headerDateLabel(),
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: subTitleColor,
                      ),
                    ),
                  ],
                ),
              if (isDesktop) const SizedBox(width: 24),
              GestureDetector(
                onTap: () => setState(() => _isDarkMode = !_isDarkMode),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _isDarkMode ? const Color(0xFF334155) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _isDarkMode ? Colors.white10 : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Icon(
                    _isDarkMode ? LucideIcons.sun : LucideIcons.moon,
                    color: _isDarkMode ? Colors.yellow : const Color(0xFF1E293B),
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildColumn(
    String title,
    List<QueueDisplayRow> items,
    Color color,
    bool isFirst,
    Color titleColor,
    Color subTitleColor, {
    bool isMobile = false,
  }) {
    final count = items.length.toString().padLeft(2, '0');
    return Expanded(
      flex: isMobile ? 0 : 1,
      child: Container(
        decoration: BoxDecoration(
          border: isMobile
              ? null
              : Border(
                  left: isFirst
                      ? BorderSide.none
                      : BorderSide(
                          color: _isDarkMode ? Colors.white.withOpacity(0.05) : const Color(0xFFE2E8F0),
                        ),
                ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 24),
              width: double.infinity,
              color: color.withOpacity(0.05),
              child: Column(
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: color,
                      letterSpacing: 2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    count,
                    style: GoogleFonts.orbitron(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: isMobile ? 0 : 1,
              child: ListView(
                padding: const EdgeInsets.all(24),
                shrinkWrap: isMobile,
                physics: isMobile ? const NeverScrollableScrollPhysics() : const BouncingScrollPhysics(),
                children: items
                    .map(
                      (r) => _buildQueueCard(
                        r,
                        color,
                        titleColor,
                        subTitleColor,
                      ),
                    )
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQueueCard(
    QueueDisplayRow row,
    Color color,
    Color titleColor,
    Color subTitleColor,
  ) {
    final Color cardBg = _isDarkMode ? const Color(0xFF1E293B) : Colors.white;
    final device = row.deviceLabel;
    final when = row.estimatedDoneAt ?? row.createdAt;

    IconData deviceIcon = LucideIcons.smartphone;
    final d = device.toLowerCase();
    if (d.contains('macbook') || d.contains('laptop')) {
      deviceIcon = LucideIcons.laptop;
    } else if (d.contains('ipad') || d.contains('tablet')) {
      deviceIcon = LucideIcons.tablet;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: !_isDarkMode
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
        border: Border.all(
          color: _isDarkMode ? Colors.white.withOpacity(0.03) : const Color(0xFFE2E8F0),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(deviceIcon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.customerName,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  device,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: subTitleColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  row.ticketNumber,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: subTitleColor.withOpacity(0.85),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _fmtClock(when),
                style: GoogleFonts.orbitron(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                row.estimatedDoneAt != null ? 'ESTIMASI' : 'MASUK',
                style: GoogleFonts.inter(
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  color: subTitleColor.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(Color bgColor, Color subTitleColor) {
    final live =
        AppConfig.hasSupabase && SupabaseBootstrap.isReady && !_queueLoadFailed;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        border: Border(
          top: BorderSide(
            color: _isDarkMode ? Colors.white10 : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'RK CELL SERVICE • KEPEMASAN NO. 12 • 0812-XXXX-XXXX',
            style: GoogleFonts.inter(
              fontSize: 10,
              color: subTitleColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: live ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                live ? 'SUPABASE LIVE' : 'DEMO / OFFLINE',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  color: live ? const Color(0xFF10B981) : const Color(0xFFF59E0B),
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
