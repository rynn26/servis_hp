import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase/supabase_bootstrap.dart';
import '../models/service_order_model.dart';
import '../models/service_status.dart';

class ServiceOrdersRepository {
  ServiceOrdersRepository._();
  static final ServiceOrdersRepository instance = ServiceOrdersRepository._();

  SupabaseClient get _client {
    if (!SupabaseBootstrap.isReady) {
      throw StateError('Supabase belum diinisialisasi');
    }
    return Supabase.instance.client;
  }

  static const _selectWithMember =
      'id, ticket_number, member_id, device_brand, device_model, device_type, complaint, status, estimated_done_at, created_at, repair_summary, total_cost, parts_cost, labor_cost, total_profit, net_profit, device_lock_note, device_lock_type, device_lock_value, initial_checklist, technician_notes, initial_checklist_completed_at, final_checklist_completed_at, warranty_terms, members ( name, whatsapp_raw, address )';

  Future<ServiceOrderModel> createIntake({
    required String memberId,
    required String deviceBrand,
    required String deviceModel,
    required String deviceType,
    required String complaint,
    DateTime? estimatedDoneAt,
    required Map<String, dynamic> initialChecklist,
    String? deviceLockNote,
    String? deviceLockType,
    String? deviceLockValue,
    double? partsCost,
  }) async {
    final payload = <String, dynamic>{
      'member_id': memberId,
      'device_brand': deviceBrand,
      'device_model': deviceModel,
      'device_type': deviceType,
      'complaint': complaint,
      'initial_checklist': initialChecklist,
      'initial_agreed_at': DateTime.now().toUtc().toIso8601String(),
      'status': ServiceStatus.waiting.dbValue,
    };
    if (estimatedDoneAt != null) {
      payload['estimated_done_at'] = estimatedDoneAt.toUtc().toIso8601String();
    }
    final lock = deviceLockNote?.trim();
    if (lock != null && lock.isNotEmpty) {
      payload['device_lock_note'] = lock;
    }
    if (deviceLockType != null) {
      payload['device_lock_type'] = deviceLockType;
    }
    if (deviceLockValue != null && deviceLockValue.isNotEmpty) {
      payload['device_lock_value'] = deviceLockValue;
    }
    if (partsCost != null) {
      payload['parts_cost'] = partsCost;
    }
    final row = await _client.from('service_orders').insert(payload).select(_selectWithMember).single();
    return ServiceOrderModel.fromMap(Map<String, dynamic>.from(row));
  }

  Future<ServiceOrderModel?> getById(String id) async {
    final row = await _client.from('service_orders').select(_selectWithMember).eq('id', id).maybeSingle();
    if (row == null) return null;
    return ServiceOrderModel.fromMap(Map<String, dynamic>.from(row));
  }

  Future<List<ServiceOrderModel>> listHistory({int limit = 200}) async {
    final res = await _client
        .from('service_orders')
        .select('*, members(name, whatsapp_raw, address)')
        .inFilter('status', ['completed', 'cancelled', 'cannot_repair'])
        .order('updated_at', ascending: false)
        .limit(limit);

    return (res as List).map((e) {
      final m = Map<String, dynamic>.from(e as Map);
      return ServiceOrderModel.fromMap(m);
    }).toList();
  }

  Future<List<ServiceOrderModel>> listRecent({int limit = 30, List<String>? statuses}) async {
    var query = _client
        .from('service_orders')
        .select(_selectWithMember);
    
    if (statuses != null && statuses.isNotEmpty) {
      query = query.inFilter('status', statuses);
    }

    final res = await query
        .order('created_at', ascending: false)
        .limit(limit);
    return (res as List<dynamic>)
        .map((e) => ServiceOrderModel.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> updateOrder(String id, Map<String, dynamic> patch) async {
    await _client.from('service_orders').update(patch).eq('id', id);
  }

  Future<void> updateStatus(String id, ServiceStatus status) async {
    await updateOrder(id, {'status': status.dbValue});
  }

  Future<void> updateRepairNote(String id, String repairSummary) async {
    await updateOrder(id, {'repair_summary': repairSummary});
  }

  Future<void> updateTotals(String id, {double? totalCost, double? partsCost, String? warrantyTerms}) async {
    final p = <String, dynamic>{};
    if (totalCost != null) p['total_cost'] = totalCost;
    if (partsCost != null) p['parts_cost'] = partsCost;
    if (warrantyTerms != null) p['warranty_terms'] = warrantyTerms;
    if (totalCost != null || partsCost != null) {
      p['net_profit'] = (totalCost ?? 0) - (partsCost ?? 0);
    }
    if (p.isEmpty) return;
    await updateOrder(id, p);
  }

  Future<void> updateChecklist(String id, Map<String, dynamic> checklistData) async {
    final type = checklistData['type'];
    if (type == 'initial' || type == 'initial_') {
      await updateOrder(id, {
        'initial_checklist': checklistData,
        'technician_notes': checklistData['notes'],
        'initial_checklist_completed_at': checklistData['completed_at'],
        'status': ServiceStatus.diagnosis.dbValue,
      });
    } else {
      await updateOrder(id, {
        'final_checklist': checklistData,
        'repair_summary': checklistData['notes'],
        'final_checklist_completed_at': checklistData['completed_at'],
        'status': ServiceStatus.completed.dbValue,
      });
    }
  }

  /// Ringkasan dashboard: service hari ini, pending aktif, pendapatan hari ini (selesai).
  Future<DashboardSummary> loadDashboardSummary() async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    final end = start.add(const Duration(days: 1));

    // Service yang masuk hari ini (berdasarkan created_at)
    final todayRes = await _client
        .from('service_orders')
        .select('id')
        .gte('created_at', start.toUtc().toIso8601String())
        .lt('created_at', end.toUtc().toIso8601String());
    final todayCount = (todayRes as List).length;

    // Revenue: order completed yang diselesaikan hari ini (berdasarkan updated_at)
    final revenueRes = await _client
        .from('service_orders')
        .select('total_cost')
        .eq('status', 'completed')
        .gte('updated_at', start.toUtc().toIso8601String())
        .lt('updated_at', end.toUtc().toIso8601String());
    var revenue = 0.0;
    for (final r in revenueRes as List) {
      final m = Map<String, dynamic>.from(r as Map);
      if (m['total_cost'] != null) {
        revenue += (m['total_cost'] as num).toDouble();
      }
    }

    final pendingRes = await _client
        .from('service_orders')
        .select('id')
        .inFilter('status', [
          'waiting',
          'diagnosis',
          'in_progress',
          'pending',
          'awaiting_confirmation',
        ]);
    final pendingCount = (pendingRes as List).length;

    return DashboardSummary(
      todayServiceCount: todayCount,
      pendingCount: pendingCount,
      todayRevenue: revenue,
    );
  }

  /// Update technician checklist (initial or final)
  Future<void> updateTechnicianChecklist({
    required String serviceOrderId,
    required Map<String, dynamic> checklistData,
  }) async {
    final isInitial = checklistData['type'] == 'initial';
    final field = isInitial ? 'initial_checklist' : 'final_checklist';
    final completedAtField = isInitial 
        ? 'initial_checklist_completed_at' 
        : 'final_checklist_completed_at';

    final payload = <String, dynamic>{
      field: checklistData,
      completedAtField: DateTime.now().toUtc().toIso8601String(),
      'technician_notes': checklistData['notes'],
    };

    await _client
        .from('service_orders')
        .update(payload)
        .eq('id', serviceOrderId);
  }

  /// Update financial information for a service order
  Future<void> updateFinancialInfo({
    required String serviceOrderId,
    double? totalCost,
    double? partsCost,
    String? repairSummary,
  }) async {
    final payload = <String, dynamic>{};
    if (totalCost != null) payload['total_cost'] = totalCost;
    if (partsCost != null) payload['parts_cost'] = partsCost;
    if (totalCost != null || partsCost != null) {
      final tc = totalCost ?? 0;
      final pc = partsCost ?? 0;
      payload['net_profit'] = tc - pc;
    }
    if (repairSummary != null) payload['repair_summary'] = repairSummary;

    if (payload.isNotEmpty) {
      await _client
          .from('service_orders')
          .update(payload)
          .eq('id', serviceOrderId);
    }
  }

  /// Get financial summary for a date range
  Future<FinancialSummary> getFinancialSummary({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final now = DateTime.now();
    final start = startDate ?? DateTime(now.year, now.month, 1);
    final end = endDate ?? DateTime(now.year, now.month + 1, 0, 23, 59, 59);

    final response = await _client
        .from('service_orders')
        .select('total_cost, parts_cost, labor_cost, total_profit, net_profit, status')
        .gte('created_at', start.toUtc().toIso8601String())
        .lte('created_at', end.toUtc().toIso8601String());

    final orders = response as List<dynamic>;
    double totalRevenue = 0;
    double totalPartsCost = 0;
    double totalLaborCost = 0;
    double totalNetProfit = 0;
    int completedCount = 0;

    for (final order in orders) {
      final data = Map<String, dynamic>.from(order as Map);
      final isCompleted = data['status'] == 'completed';
      if (isCompleted) {
        completedCount++;
        final tc = (data['total_cost'] as num?)?.toDouble() ?? 0;
        final pc = (data['parts_cost'] as num?)?.toDouble() ?? 0;
        totalRevenue += tc;
        totalPartsCost += pc;
        if (data['net_profit'] != null) {
          totalNetProfit += (data['net_profit'] as num).toDouble();
        } else {
          totalNetProfit += (tc - pc);
        }
      }
    }
    totalLaborCost = totalNetProfit; // identik dengan laba bersih

    return FinancialSummary(
      totalRevenue: totalRevenue,
      totalPartsCost: totalPartsCost,
      totalLaborCost: totalLaborCost,
      totalNetProfit: totalNetProfit,
      completedOrders: completedCount,
      totalOrders: orders.length,
      startDate: start,
      endDate: end,
    );
  }
}

class DashboardSummary {
  const DashboardSummary({
    required this.todayServiceCount,
    required this.pendingCount,
    required this.todayRevenue,
  });

  final int todayServiceCount;
  final int pendingCount;
  final double todayRevenue;
}

class FinancialSummary {
  const FinancialSummary({
    required this.totalRevenue,
    required this.totalPartsCost,
    required this.totalLaborCost,
    required this.totalNetProfit,
    required this.completedOrders,
    required this.totalOrders,
    required this.startDate,
    required this.endDate,
  });

  final double totalRevenue;
  final double totalPartsCost;
  final double totalLaborCost;
  final double totalNetProfit;
  final int completedOrders;
  final int totalOrders;
  final DateTime startDate;
  final DateTime endDate;

  double get averageOrderValue {
    return completedOrders > 0 ? totalRevenue / completedOrders : 0.0;
  }

  double get profitMargin {
    return totalRevenue > 0 ? (totalNetProfit / totalRevenue) * 100 : 0.0;
  }
}
