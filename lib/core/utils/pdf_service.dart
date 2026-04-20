import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:rk_cell/models/service_order_model.dart';
import 'package:rk_cell/models/member_model.dart';

class PdfService {
  static Future<void> generateIntakeReceipt(ServiceOrderModel order) async {
    final pdf = pw.Document();
    final dateStr = order.createdAt != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(order.createdAt!)
        : '-';
    final estStr = order.estimatedDoneAt != null
        ? DateFormat('dd/MM/yyyy').format(order.estimatedDoneAt!)
        : 'Belum diatur';

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text('RK CELL SERVICE',
                          style: pw.TextStyle(
                              fontSize: 24, fontWeight: pw.FontWeight.bold)),
                      pw.Text('TANDA TERIMA SERVICE',
                          style: pw.TextStyle(fontSize: 16)),
                      pw.SizedBox(height: 8),
                      pw.Text('No. Tiket: ${order.ticketNumber}',
                          style: pw.TextStyle(fontSize: 14)),
                      pw.Text('Tanggal: $dateStr',
                          style: pw.TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                pw.SizedBox(height: 32),
                pw.Divider(),
                pw.SizedBox(height: 16),
                _buildSection(pdf, 'DATA PELANGGAN', [
                  'Nama: ${order.memberName ?? "-"}',
                  'WhatsApp: ${order.memberWhatsappRaw ?? "-"}',
                  'Alamat: ${order.memberAddress ?? "-"}',
                ]),
                pw.SizedBox(height: 24),
                _buildSection(pdf, 'DATA PERANGKAT', [
                  'Perangkat: ${order.deviceLine}',
                  'Tipe: ${order.deviceType}',
                  'Keluhan: ${order.complaint}',
                ]),
                pw.SizedBox(height: 24),
                _buildSection(pdf, 'ESTIMASI', [
                  'Estimasi Selesai: $estStr',
                ]),
                pw.SizedBox(height: 32),
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      children: [
                        pw.Text('Hormat Kami,'),
                        pw.SizedBox(height: 60),
                        pw.Text('( RK CELL SERVICE )'),
                      ],
                    ),
                    pw.Column(
                      children: [
                        pw.Text('Pelanggan,'),
                        pw.SizedBox(height: 60),
                        pw.Text('( ${order.memberName ?? "..........."} )'),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 32),
                pw.Center(
                  child: pw.Text(
                    'Simpan nota ini sebagai bukti pengambilan perangkat.',
                    style: pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generateFinalReceipt(ServiceOrderModel order) async {
    final pdf = pw.Document();
    final dateStr = order.completedAt != null
        ? DateFormat('dd/MM/yyyy HH:mm').format(order.completedAt!)
        : DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now());
    
    final warranty = _getWarrantyText(order);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(32),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text('RK CELL SERVICE',
                          style: pw.TextStyle(
                              fontSize: 24, fontWeight: pw.FontWeight.bold)),
                      pw.Text('NOTA SERVICE SELESAI',
                          style: pw.TextStyle(fontSize: 16)),
                      pw.SizedBox(height: 8),
                      pw.Text('No. Tiket: ${order.ticketNumber}',
                          style: pw.TextStyle(fontSize: 14)),
                      pw.Text('Tanggal Selesai: $dateStr',
                          style: pw.TextStyle(fontSize: 12)),
                    ],
                  ),
                ),
                pw.SizedBox(height: 32),
                pw.Divider(),
                pw.SizedBox(height: 16),
                _buildSection(pdf, 'DATA PELANGGAN', [
                  'Nama: ${order.memberName ?? "-"}',
                  'Perangkat: ${order.deviceLine}',
                ]),
                pw.SizedBox(height: 24),
                _buildSection(pdf, 'DETAIL PERBAIKAN', [
                  'Tindakan: ${order.repairSummary ?? order.technicianNotes ?? "Perbaikan umum"}',
                ]),
                pw.SizedBox(height: 24),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('TOTAL BIAYA:',
                        style: pw.TextStyle(
                            fontSize: 16, fontWeight: pw.FontWeight.bold)),
                    pw.Text('Rp ${NumberFormat("#,###").format(order.totalCost ?? 0)}',
                        style: pw.TextStyle(
                            fontSize: 20, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.SizedBox(height: 32),
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.black),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('MASA GARANSI:',
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      pw.Text(warranty),
                    ],
                  ),
                ),
                pw.SizedBox(height: 48),
                pw.Spacer(),
                pw.Center(
                  child: pw.Column(
                    children: [
                      pw.Text('Terima kasih telah mempercayakan perbaikan perangkat Anda kepada kami.'),
                      pw.Text('RK CELL SERVICE - Solusi Gadget Anda'),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static Future<void> generateMemberCard(MemberModel member) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(85.6 * PdfPageFormat.mm, 53.98 * PdfPageFormat.mm), // ID Card Size
        margin: pw.EdgeInsets.zero,
        build: (pw.Context context) {
          return pw.Container(
            decoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFF0F172A), // Dark Navy
            ),
            child: pw.Stack(
              children: [
                // Accents
                pw.Positioned(
                  top: -20,
                  right: -20,
                  child: pw.Container(
                    width: 100,
                    height: 100,
                    decoration: pw.BoxDecoration(
                      color: const PdfColor.fromInt(0x1A2563EB), // 10% opacity blue
                      shape: pw.BoxShape.circle,
                    ),
                  ),
                ),
                pw.Padding(
                  padding: const pw.EdgeInsets.all(16),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Row(
                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                        children: [
                          pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('RK CELL SERVICE',
                                  style: pw.TextStyle(
                                      color: PdfColors.white,
                                      fontSize: 10,
                                      fontWeight: pw.FontWeight.bold,
                                      letterSpacing: 1.2)),
                              pw.Text('MEMBERSHIP CARD',
                                  style: pw.TextStyle(
                                      color: PdfColors.blue300,
                                      fontSize: 6,
                                      fontWeight: pw.FontWeight.bold,
                                      letterSpacing: 1)),
                            ],
                          ),
                          pw.Container(
                            width: 15,
                            height: 15,
                            decoration: const pw.BoxDecoration(
                              color: PdfColors.blue600,
                              shape: pw.BoxShape.circle,
                            ),
                            child: pw.Center(
                              child: pw.Container(
                                width: 8,
                                height: 8,
                                decoration: const pw.BoxDecoration(
                                  color: PdfColors.white,
                                  shape: pw.BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      pw.Spacer(),
                      pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(member.name.toUpperCase(),
                                    style: pw.TextStyle(
                                        color: PdfColors.white,
                                        fontSize: 12,
                                        fontWeight: pw.FontWeight.bold)),
                                pw.SizedBox(height: 2),
                                pw.Text('WA: ${member.whatsappRaw}',
                                    style: pw.TextStyle(
                                        color: PdfColors.grey400, fontSize: 7)),
                                pw.SizedBox(height: 12),
                                pw.Text('ID: ${member.id.substring(0, 18).toUpperCase()}',
                                    style: pw.TextStyle(
                                        color: PdfColors.blue400,
                                        fontSize: 5,
                                        fontWeight: pw.FontWeight.bold)),
                              ],
                            ),
                          ),
                          pw.Container(
                            padding: const pw.EdgeInsets.all(4),
                            decoration: pw.BoxDecoration(
                              color: PdfColors.white,
                              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
                            ),
                            child: pw.BarcodeWidget(
                              barcode: pw.Barcode.qrCode(),
                              data: member.id,
                              width: 35,
                              height: 35,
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
        },
      ),
    );

    await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save());
  }

  static pw.Widget _buildSection(pw.Document pdf, String title, List<String> items) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title,
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700)),
        pw.SizedBox(height: 8),
        ...items.map((item) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 4),
          child: pw.Text(item, style: const pw.TextStyle(fontSize: 12)),
        )),
      ],
    );
  }

  static String _getWarrantyText(ServiceOrderModel o) {
    if (o.warrantyTerms == null || o.warrantyTerms == 'TANPA GARANSI') {
      return 'Tidak Ada Garansi';
    }
    
    final terms = o.warrantyTerms!;
    final daysMatch = RegExp(r'(\d+)').firstMatch(terms);
    if (daysMatch != null) {
      final days = int.parse(daysMatch.group(1)!);
      final base = o.completedAt ?? o.updatedAt ?? DateTime.now();
      final end = base.add(Duration(days: days));
      return '$terms (Berlaku s/d ${DateFormat('dd/MM/yyyy').format(end)})';
    }
    
    return terms;
  }
}
