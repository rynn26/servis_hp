import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase/supabase_bootstrap.dart';
import '../models/member_model.dart';

class MembersRepository {
  MembersRepository._();
  static final MembersRepository instance = MembersRepository._();

  SupabaseClient get _client {
    if (!SupabaseBootstrap.isReady) {
      throw StateError('Supabase belum diinisialisasi');
    }
    return Supabase.instance.client;
  }

  Future<MemberModel?> findById(String id) async {
    final row = await _client.from('members').select().eq('id', id).maybeSingle();
    if (row == null) return null;
    return MemberModel.fromMap(Map<String, dynamic>.from(row));
  }

  Future<MemberModel?> findByWhatsappNormalized(String normalized) async {
    final row = await _client
        .from('members')
        .select()
        .eq('whatsapp_normalized', normalized)
        .maybeSingle();
    if (row == null) return null;
    return MemberModel.fromMap(Map<String, dynamic>.from(row));
  }

  Future<MemberModel?> findByNfcUid(String nfcUid) async {
    final row = await _client
        .from('members')
        .select()
        .eq('nfc_uid', nfcUid)
        .maybeSingle();
    if (row == null) return null;
    return MemberModel.fromMap(Map<String, dynamic>.from(row));
  }

  Future<List<MemberModel>> listMembers({String? search, int limit = 100}) async {
    var q = _client.from('members').select().order('created_at', ascending: false).limit(limit);
    final res = await q;
    final list = (res as List<dynamic>).map((e) => MemberModel.fromMap(Map<String, dynamic>.from(e as Map))).toList();
    if (search == null || search.trim().isEmpty) return list;
    final s = search.toLowerCase();
    return list
        .where((m) =>
            m.name.toLowerCase().contains(s) ||
            m.whatsappRaw.contains(search) ||
            m.whatsappNormalized.contains(s))
        .toList();
  }

  Future<MemberModel> upsertByWhatsapp({
    required String name,
    required String whatsappRaw,
    required String whatsappNormalized,
    String? address,
  }) async {
    final existing = await findByWhatsappNormalized(whatsappNormalized);
    if (existing != null) {
      final patch = <String, dynamic>{};
      if (existing.name != name) patch['name'] = name;
      if (existing.whatsappRaw != whatsappRaw) patch['whatsapp_raw'] = whatsappRaw;
      if (address != null && address.trim().isNotEmpty && existing.address != address.trim()) {
        patch['address'] = address.trim();
      }
      if (patch.isNotEmpty) {
        await _client.from('members').update(patch).eq('id', existing.id);
      }
      return MemberModel(
        id: existing.id,
        name: name,
        whatsappRaw: whatsappRaw,
        whatsappNormalized: whatsappNormalized,
        address: (address != null && address.trim().isNotEmpty) ? address.trim() : existing.address,
        qrToken: existing.qrToken,
        nfcUid: existing.nfcUid,
      );
    }
    final insertPayload = <String, dynamic>{
      'name': name,
      'whatsapp_raw': whatsappRaw,
      'whatsapp_normalized': whatsappNormalized,
    };
    if (address != null && address.trim().isNotEmpty) {
      insertPayload['address'] = address.trim();
    }
    final ins = await _client.from('members').insert(insertPayload).select().single();
    return MemberModel.fromMap(Map<String, dynamic>.from(ins));
  }

  Future<void> updateMember({
    required String id,
    String? name,
    String? notes,
    String? address,
    String? nfcUid,
    String? whatsappRaw,
    String? whatsappNormalized,
  }) async {
    final patch = <String, dynamic>{};
    if (name != null) patch['name'] = name;
    if (notes != null) patch['notes'] = notes;
    if (address != null) patch['address'] = address;
    if (nfcUid != null) patch['nfc_uid'] = nfcUid;
    if (whatsappRaw != null) patch['whatsapp_raw'] = whatsappRaw;
    if (whatsappNormalized != null) patch['whatsapp_normalized'] = whatsappNormalized;
    if (patch.isEmpty) return;
    await _client.from('members').update(patch).eq('id', id);
  }

  /// Get all members
  Future<List<MemberModel>> getAllMembers() async {
    final response = await _client
        .from('members')
        .select('id, name, whatsapp_raw, whatsapp_normalized, address, nfc_uid, qr_token, created_at')
        .order('created_at', ascending: false);
    
    return (response as List<dynamic>)
        .map((json) => MemberModel.fromMap(json as Map<String, dynamic>))
        .toList();
  }
}
