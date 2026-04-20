import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:nfc_manager/nfc_manager.dart';

/// NFC service for member identification
class NfcService {
  static bool _isSessionActive = false;

  /// Check if NFC is available
  static Future<bool> isAvailable() async {
    try {
      return await NfcManager.instance.isAvailable();
    } catch (e) {
      if (kDebugMode) print('NFC availability check error: $e');
      return false;
    }
  }

  /// Start NFC session to read member UID.
  /// Returns the hex UID string, or null on timeout / error.
  static Future<String?> readMemberUid({
    Duration timeout = const Duration(seconds: 30),
  }) async {
    if (!await isAvailable()) return null;

    final completer = Completer<String?>();

    try {
      _isSessionActive = true;

      if (kDebugMode) print('DEBUG NFC: Starting session...');

      await NfcManager.instance.startSession(
        alertMessage: 'Tempelkan KTP / NFC tag ke belakang HP',
        onDiscovered: (NfcTag tag) async {
          if (kDebugMode) {
            print('DEBUG NFC: Tag discovered!');
            print('DEBUG NFC: Tag data keys: ${tag.data.keys.toList()}');
            // Print full structure for debugging
            for (final key in tag.data.keys) {
              final value = tag.data[key];
              if (value is Map) {
                print('DEBUG NFC: [$key] keys: ${value.keys.toList()}');
              } else {
                print('DEBUG NFC: [$key] = $value');
              }
            }
          }

          try {
            final uid = _extractUid(tag);

            if (uid != null && uid.isNotEmpty) {
              if (kDebugMode) print('DEBUG NFC: UID extracted = $uid');
              if (!completer.isCompleted) completer.complete(uid);
            } else {
              if (kDebugMode) print('DEBUG NFC: Could not extract UID from tag');
              if (!completer.isCompleted) completer.complete(null);
            }
          } catch (e) {
            if (kDebugMode) print('DEBUG NFC: Error parsing tag: $e');
            if (!completer.isCompleted) completer.complete(null);
          }

          // Stop session after reading
          try {
            await NfcManager.instance.stopSession();
          } catch (_) {}
          _isSessionActive = false;
        },
        onError: (error) async {
          if (kDebugMode) print('DEBUG NFC: Session error: $error');
          if (!completer.isCompleted) completer.complete(null);
          _isSessionActive = false;
        },
      );

      // Race between tag discovery and timeout
      final result = await completer.future.timeout(
        timeout,
        onTimeout: () {
          if (kDebugMode) print('DEBUG NFC: Session timed out');
          stopSession();
          return null;
        },
      );

      return result;
    } catch (e) {
      if (kDebugMode) print('DEBUG NFC: Unexpected error: $e');
      _isSessionActive = false;
      if (!completer.isCompleted) completer.complete(null);
      return null;
    }
  }

  /// Extract UID from NFC tag by trying all known tag technology paths.
  /// nfc_manager uses 'identifier' as the key for UID bytes across all types.
  static String? _extractUid(NfcTag tag) {
    List<int>? uid;

    // Priority order for UID extraction:
    // 1. NfcA (ISO 14443-3A) – most NFC tags & cards
    uid ??= _getIdentifier(tag, 'nfca');

    // 2. NfcB (ISO 14443-3B) – Indonesian e-KTP uses this
    uid ??= _getIdentifier(tag, 'nfcb');

    // 3. IsoDep (ISO 14443-4) – smart cards
    uid ??= _getIdentifier(tag, 'isodep');

    // 4. MifareClassic – older access cards
    uid ??= _getIdentifier(tag, 'mifareclassic');

    // 5. MifareUltralight – thin sticker tags
    uid ??= _getIdentifier(tag, 'mifareultralight');

    // 6. Ndef
    uid ??= _getIdentifier(tag, 'ndef');

    // 7. NdefFormatable
    uid ??= _getIdentifier(tag, 'ndefformatable');

    // 8. NfcF (FeliCa, JIS 6319-4)
    uid ??= _getIdentifier(tag, 'nfcf');

    // 9. NfcV (ISO 15693)
    uid ??= _getIdentifier(tag, 'nfcv');

    // 10. Fallback – search ALL keys for an 'identifier' field
    if (uid == null) {
      for (final key in tag.data.keys) {
        uid = _getIdentifier(tag, key);
        if (uid != null) {
          if (kDebugMode) print('DEBUG NFC: Found UID via fallback key "$key"');
          break;
        }
      }
    }

    if (uid == null || uid.isEmpty) return null;

    // Convert byte array to uppercase hex string
    return uid.map((b) => b.toRadixString(16).padLeft(2, '0')).join('').toUpperCase();
  }

  /// Safely extract the 'identifier' list from a tag technology map.
  static List<int>? _getIdentifier(NfcTag tag, String techKey) {
    final techData = tag.data[techKey];
    if (techData == null) return null;

    if (techData is Map) {
      final id = techData['identifier'];
      if (id is List) {
        final bytes = List<int>.from(id);
        if (bytes.isNotEmpty) {
          if (kDebugMode) print('DEBUG NFC: UID from "$techKey": $bytes');
          return bytes;
        }
      }
    }
    return null;
  }

  /// Stop NFC session if active
  static void stopSession() {
    if (!_isSessionActive) return;
    try {
      NfcManager.instance.stopSession();
      _isSessionActive = false;
    } catch (e) {
      if (kDebugMode) print('DEBUG NFC: Error stopping session: $e');
    }
  }

  /// Format NFC UID for display (e.g. "04A3-2B1C-7D00")
  static String formatUidForDisplay(String uid) {
    if (uid.length <= 8) return uid;
    final parts = <String>[];
    for (int i = 0; i < uid.length; i += 4) {
      final end = (i + 4 > uid.length) ? uid.length : i + 4;
      parts.add(uid.substring(i, end));
    }
    return parts.join('-');
  }

  /// Validate NFC UID format (hex string, min 8 chars)
  static bool isValidUid(String uid) {
    return RegExp(r'^[0-9a-fA-F]{4,}$').hasMatch(uid);
  }
}
