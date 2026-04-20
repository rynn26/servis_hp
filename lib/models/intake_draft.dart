import 'package:rk_cell/models/device_lock_type.dart';

/// Data sementara alur intake: form → checklist → foto → simpan ke Supabase.
class IntakeDraft {
  IntakeDraft({
    required this.customerName,
    required this.whatsappRaw,
    required this.whatsappNormalized,
    required this.deviceLine,
    required this.complaint,
    required this.deviceTypeUi,
    this.estimatedDoneAt,
    this.memberAddress,
    this.deviceLockNote,
    this.deviceLockType,
    this.deviceLockValue,
    this.estimatedPartsCost,
  });

  final String customerName;
  final String whatsappRaw;
  final String whatsappNormalized;
  /// Alamat dari form intake; disimpan ke `members.address` saat submit.
  final String? memberAddress;
  /// PIN / pola / catatan akses perangkat → `service_orders.device_lock_note`.
  final String? deviceLockNote;
  /// Tipe kunci perangkat → `service_orders.device_lock_type`.
  final DeviceLockType? deviceLockType;
  /// Nilai kunci perangkat (encrypted) → `service_orders.device_lock_value`.
  final String? deviceLockValue;
  /// Modal / sparepart (opsional) → `service_orders.parts_cost`.
  final double? estimatedPartsCost;
  /// Satu baris "Merk tipe" dari form; dipisah jadi brand/model untuk DB.
  final String deviceLine;
  final String complaint;
  /// Android | iPhone (UI)
  final String deviceTypeUi;
  final DateTime? estimatedDoneAt;

  late final String deviceBrand = _splitBrand();
  late final String deviceModel = _splitModel();

  String _splitBrand() {
    final parts = deviceLine.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty ? parts.first : '-';
  }

  String _splitModel() {
    final parts = deviceLine.trim().split(RegExp(r'\s+'));
    if (parts.length <= 1) return '-';
    return parts.sublist(1).join(' ');
  }

  /// Kolom `device_type` di DB.
  String get dbDeviceType {
    final t = deviceTypeUi.toLowerCase();
    if (t.contains('laptop') || t.contains('pc')) return 'laptop';
    return 'smartphone';
  }
}
