import 'service_status.dart';

class ServiceOrderModel {
  const ServiceOrderModel({
    required this.id,
    required this.ticketNumber,
    required this.memberId,
    required this.deviceBrand,
    required this.deviceModel,
    required this.deviceType,
    required this.complaint,
    required this.status,
    this.estimatedDoneAt,
    this.createdAt,
    this.repairSummary,
    this.totalCost,
    this.partsCost,
    this.laborCost,
    this.totalProfit,
    this.netProfit,
    this.deviceLockNote,
    this.deviceLockType,
    this.deviceLockValue,
    this.initialChecklist,
    this.technicianNotes,
    this.initialChecklistCompletedAt,
    this.finalChecklistCompletedAt,
    this.finalReceiptPrintedAt,
    this.memberName,
    this.memberWhatsappRaw,
    this.memberAddress,
    this.updatedAt,
    this.completedAt,
    this.finalChecklist,
    this.warrantyTerms,
  });

  final String id;
  final String ticketNumber;
  final String memberId;
  final String deviceBrand;
  final String deviceModel;
  final String deviceType;
  final String complaint;
  final ServiceStatus status;
  final DateTime? estimatedDoneAt;
  final DateTime? createdAt;
  final String? repairSummary;
  final double? totalCost;
  final double? partsCost;
  final double? laborCost;
  final double? totalProfit;
  final double? netProfit;
  final String? deviceLockNote;
  final String? deviceLockType;
  final String? deviceLockValue;
  final Map<String, dynamic>? initialChecklist;
  final String? technicianNotes;
  final DateTime? initialChecklistCompletedAt;
  final DateTime? finalChecklistCompletedAt;
  final DateTime? finalReceiptPrintedAt;
  final String? memberName;
  final String? memberWhatsappRaw;
  final String? memberAddress;
  final DateTime? updatedAt;
  final DateTime? completedAt;
  final Map<String, dynamic>? finalChecklist;
  final String? warrantyTerms;

  /// Omset / laba kotor (tagihan ke pelanggan).
  double? get grossProfit => totalCost;

  /// Laba setelah modal sparepart.
  double? get netProfitAfterParts {
    final t = totalCost;
    if (t == null) return null;
    final p = partsCost ?? 0;
    return t - p;
  }

  String get deviceLine {
    if (deviceBrand.isEmpty && deviceModel.isEmpty) return deviceType;
    if (deviceModel.isEmpty) return deviceBrand;
    if (deviceBrand.isEmpty) return deviceModel;
    return '$deviceBrand $deviceModel';
  }

  factory ServiceOrderModel.fromMap(Map<String, dynamic> m) {
    final member = m['members'];
    String? mn;
    String? mw;
    String? ma;
    if (member is Map<String, dynamic>) {
      mn = member['name'] as String?;
      mw = member['whatsapp_raw'] as String?;
      ma = member['address'] as String?;
    }
    Map<String, dynamic>? ic;
    final rawIc = m['initial_checklist'];
    if (rawIc is Map<String, dynamic>) {
      ic = Map<String, dynamic>.from(rawIc);
    }
    return ServiceOrderModel(
      id: m['id'] as String,
      ticketNumber: (m['ticket_number'] as String?) ?? '',
      memberId: m['member_id'] as String,
      deviceBrand: (m['device_brand'] as String?) ?? '',
      deviceModel: (m['device_model'] as String?) ?? '',
      deviceType: (m['device_type'] as String?) ?? 'smartphone',
      complaint: (m['complaint'] as String?) ?? '',
      status: ServiceStatus.tryParse(m['status'] as String?) ??
          ServiceStatus.waiting,
      estimatedDoneAt: m['estimated_done_at'] != null
          ? DateTime.tryParse(m['estimated_done_at'] as String)
          : null,
      createdAt: m['created_at'] != null
          ? DateTime.tryParse(m['created_at'] as String)
          : null,
      repairSummary: m['repair_summary'] as String?,
      totalCost: (m['total_cost'] as num?)?.toDouble(),
      partsCost: (m['parts_cost'] as num?)?.toDouble(),
      laborCost: (m['labor_cost'] as num?)?.toDouble(),
      totalProfit: (m['total_profit'] as num?)?.toDouble(),
      netProfit: (m['net_profit'] as num?)?.toDouble(),
      deviceLockNote: m['device_lock_note'] as String?,
      deviceLockType: m['device_lock_type'] as String?,
      deviceLockValue: m['device_lock_value'] as String?,
      initialChecklist: ic,
      technicianNotes: m['technician_notes'] as String?,
      initialChecklistCompletedAt: m['initial_checklist_completed_at'] != null
          ? DateTime.tryParse(m['initial_checklist_completed_at'] as String)
          : null,
      finalChecklistCompletedAt: m['final_checklist_completed_at'] != null
          ? DateTime.tryParse(m['final_checklist_completed_at'] as String)
          : null,
      finalReceiptPrintedAt: m['final_receipt_printed_at'] != null
          ? DateTime.tryParse(m['final_receipt_printed_at'] as String)
          : null,
      memberName: mn,
      memberWhatsappRaw: mw,
      memberAddress: ma,
      updatedAt: m['updated_at'] != null
          ? DateTime.tryParse(m['updated_at'] as String)
          : null,
      completedAt: m['completed_at'] != null
          ? DateTime.tryParse(m['completed_at'] as String)
          : null,
      finalChecklist: m['final_checklist'] is Map<String, dynamic>
          ? Map<String, dynamic>.from(m['final_checklist'])
          : null,
      warrantyTerms: m['warranty_terms'] as String?,
    );
  }
}
