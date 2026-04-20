import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase/supabase_bootstrap.dart';

class ServicePhotosRepository {
  ServicePhotosRepository._();
  static final ServicePhotosRepository instance = ServicePhotosRepository._();

  static const bucket = 'service-photos';

  SupabaseClient get _client {
    if (!SupabaseBootstrap.isReady) {
      throw StateError('Supabase belum diinisialisasi');
    }
    return Supabase.instance.client;
  }

  /// Kompresi untuk foto intake (JPEG, batas lebar/tinggi, kualitas).
  static Future<Uint8List> compressPhotoForUpload(Uint8List raw) async {
    if (raw.isEmpty) return raw;
    try {
      final out = await FlutterImageCompress.compressWithList(
        raw,
        quality: 82,
        minWidth: 1920,
        minHeight: 1920,
        format: CompressFormat.jpeg,
      );
      if (out.isNotEmpty) return Uint8List.fromList(out);
    } catch (e) {
      debugPrint('compressPhotoForUpload: $e');
    }
    return raw;
  }

  /// TTD biasanya PNG dari kanvas — dikecilkan jadi JPEG untuk hemat storage.
  static Future<Uint8List> compressSignatureForUpload(Uint8List pngBytes) async {
    if (pngBytes.isEmpty) return pngBytes;
    try {
      final out = await FlutterImageCompress.compressWithList(
        pngBytes,
        quality: 88,
        minWidth: 1200,
        minHeight: 600,
        format: CompressFormat.jpeg,
      );
      if (out.isNotEmpty) return Uint8List.fromList(out);
    } catch (e) {
      debugPrint('compressSignatureForUpload: $e');
    }
    return pngBytes;
  }

  /// Unggah tanda tangan pelanggan; mengembalikan path di bucket (bukan URL publik).
  Future<String> uploadCustomerSignature({
    required String serviceOrderId,
    required Uint8List signaturePngBytes,
  }) async {
    final jpeg = await compressSignatureForUpload(signaturePngBytes);
    final path = '$serviceOrderId/customer_signature_${DateTime.now().millisecondsSinceEpoch}.jpg';
    try {
      await _client.storage.from(bucket).uploadBinary(
            path,
            jpeg,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );
    } on StorageException catch (e) {
      throw Exception(
        'Storage TTD gagal (${e.statusCode ?? '?'}): ${e.message}. '
        'Pastikan bucket "$bucket" dan policy INSERT untuk authenticated.',
      );
    }
    return path;
  }

  Future<void> uploadIntakePhoto({
    required String serviceOrderId,
    required String kind,
    required XFile file,
  }) async {
    var bytes = await file.readAsBytes();
    if (bytes.isEmpty) {
      throw Exception('File foto kosong — coba ambil ulang dari kamera atau galeri.');
    }

    try {
      final compressed = await compressPhotoForUpload(bytes);
      if (compressed.isNotEmpty) {
        bytes = compressed;
      }
    } catch (_) {}

    final path = '$serviceOrderId/${kind}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    const contentType = 'image/jpeg';

    try {
      await _client.storage.from(bucket).uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              upsert: true,
              contentType: contentType,
            ),
          );
    } on StorageException catch (e) {
      throw Exception(
        'Storage gagal (${e.statusCode ?? '?'}): ${e.message}. '
        'Pastikan bucket "$bucket" ada di Supabase dan policy INSERT untuk role authenticated sudah dijalankan (migrasi storage).',
      );
    }

    String dbKind = ['front', 'back', 'damage', 'after_repair'].contains(kind) ? kind : 'after_repair';

    try {
      await _client.from('service_photos').insert({
        'service_order_id': serviceOrderId,
        'kind': dbKind,
        'storage_path': path,
        'caption': kind,
      });
    } catch (e) {
      throw Exception('Foto terunggah tapi gagal simpan metadata service_photos: $e');
    }
  }

  Future<void> uploadIfPresent({
    required String serviceOrderId,
    required String kind,
    XFile? file,
  }) async {
    if (file == null) return;
    await uploadIntakePhoto(serviceOrderId: serviceOrderId, kind: kind, file: file);
  }

  /// Bucket privat: tampilkan file di UI lewat URL bertanda tangan (bukan getPublicUrl).
  Future<String> createSignedUrl(String storagePath, {int expiresInSeconds = 3600}) async {
    return _client.storage.from(bucket).createSignedUrl(storagePath, expiresInSeconds);
  }

  Future<List<Map<String, dynamic>>> getPhotosForOrder(String serviceOrderId) async {
    final res = await _client
        .from('service_photos')
        .select()
        .eq('service_order_id', serviceOrderId)
        .order('created_at', ascending: true);
    return List<Map<String, dynamic>>.from(res as List);
  }
}
