import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase/supabase_bootstrap.dart';
import '../models/queue_display_row.dart';
import '../models/service_status.dart';

/// Muat & langgan perubahan antrian untuk layar monitoring (Realtime Supabase).
class MonitoringRepository {
  MonitoringRepository._();

  static final MonitoringRepository instance = MonitoringRepository._();

  /// Aliran daftar order terbaru. Tanpa Supabase, satu emisi data demo.
  Stream<List<QueueDisplayRow>> watchBoard() async* {
    if (!SupabaseBootstrap.isReady) {
      yield QueueDisplayRow.demoBoard();
      return;
    }
    final client = Supabase.instance.client;
    yield await _fetch(client);
    yield* client
        .from('service_orders')
        .stream(primaryKey: const ['id'])
        .asyncMap((_) => _fetch(client));
  }

  static Future<List<QueueDisplayRow>> _fetch(SupabaseClient client) async {
    final res = await client
        .from('service_orders')
        .select(
          'id, ticket_number, status, estimated_done_at, device_brand, device_model, device_type, created_at, members ( name )',
        )
        .order('created_at', ascending: false)
        .limit(80);

    final list = res as List<dynamic>;
    return list.map((e) => _parseRow(e as Map<String, dynamic>)).toList();
  }

  static QueueDisplayRow _parseRow(Map<String, dynamic> m) {
    final member = m['members'];
    String name = '—';
    if (member is Map<String, dynamic>) {
      name = (member['name'] as String?)?.trim().isNotEmpty == true
          ? member['name'] as String
          : '—';
    }
    final status = ServiceStatus.tryParse(m['status'] as String?) ??
        ServiceStatus.waiting;
    return QueueDisplayRow(
      id: m['id'] as String,
      ticketNumber: (m['ticket_number'] as String?) ?? '—',
      status: status,
      customerName: name,
      deviceBrand: (m['device_brand'] as String?) ?? '',
      deviceModel: (m['device_model'] as String?) ?? '',
      deviceType: (m['device_type'] as String?) ?? 'smartphone',
      estimatedDoneAt: m['estimated_done_at'] != null
          ? DateTime.tryParse(m['estimated_done_at'] as String)
          : null,
      createdAt: DateTime.tryParse(m['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
