import 'service_status.dart';

/// Satu baris untuk layar monitoring (gabungan order + nama pelanggan).
class QueueDisplayRow {
  const QueueDisplayRow({
    required this.id,
    required this.ticketNumber,
    required this.status,
    required this.customerName,
    required this.deviceBrand,
    required this.deviceModel,
    required this.deviceType,
    this.estimatedDoneAt,
    required this.createdAt,
  });

  final String id;
  final String ticketNumber;
  final ServiceStatus status;
  final String customerName;
  final String deviceBrand;
  final String deviceModel;
  final String deviceType;
  final DateTime? estimatedDoneAt;
  final DateTime createdAt;

  String get deviceLabel {
    final b = deviceBrand.trim();
    final m = deviceModel.trim();
    if (b.isEmpty && m.isEmpty) return deviceType;
    if (b.isEmpty) return m;
    if (m.isEmpty) return b;
    return '$b $m';
  }

  static List<QueueDisplayRow> demoBoard() {
    final base = DateTime(2026, 4, 18);
    return [
      QueueDisplayRow(
        id: '1',
        ticketNumber: 'SRV-DEMO-0001',
        status: ServiceStatus.waiting,
        customerName: 'Aditya Pratama',
        deviceBrand: 'Apple',
        deviceModel: 'iPhone 13 Pro',
        deviceType: 'smartphone',
        estimatedDoneAt: null,
        createdAt: base,
      ),
      QueueDisplayRow(
        id: '2',
        ticketNumber: 'SRV-DEMO-0002',
        status: ServiceStatus.inProgress,
        customerName: 'Siti Aminah',
        deviceBrand: 'Samsung',
        deviceModel: 'S23 Ultra',
        deviceType: 'smartphone',
        estimatedDoneAt: null,
        createdAt: base,
      ),
      QueueDisplayRow(
        id: '3',
        ticketNumber: 'SRV-DEMO-0003',
        status: ServiceStatus.completed,
        customerName: 'Budi Hartono',
        deviceBrand: 'Apple',
        deviceModel: 'MacBook Air M1',
        deviceType: 'laptop',
        estimatedDoneAt: null,
        createdAt: base,
      ),
    ];
  }
}
