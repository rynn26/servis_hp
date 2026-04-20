import 'package:encrypt/encrypt.dart';

/// Utility class for encrypting and decrypting sensitive device lock data
class SecurityUtils {
  static final _key = Key.fromLength(32); // 256-bit key
  static final _iv = IV.fromLength(16);   // 128-bit IV
  static final _encrypter = Encrypter(AES(_key));

  /// Encrypt sensitive lock data (PIN, pattern, password)
  static String encryptLockData(String plainText) {
    if (plainText.isEmpty) return '';
    final encrypted = _encrypter.encrypt(plainText, iv: _iv);
    return encrypted.base64;
  }

  /// Decrypt sensitive lock data
  static String? decryptLockData(String encryptedText) {
    if (encryptedText.isEmpty) return null;
    try {
      final encrypted = Encrypted.fromBase64(encryptedText);
      final decrypted = _encrypter.decrypt(encrypted, iv: _iv);
      return decrypted;
    } catch (e) {
      // Return null if decryption fails
      return null;
    }
  }

  /// Mask sensitive data for display (e.g., "****1234")
  static String maskSensitiveData(String data, {int visibleChars = 4}) {
    if (data.length <= visibleChars) return data;
    final stars = '*' * (data.length - visibleChars);
    final visible = data.substring(data.length - visibleChars);
    return '$stars$visible';
  }

  /// Validate PIN format (4-8 digits)
  static bool isValidPin(String pin) {
    return RegExp(r'^\d{4,8}$').hasMatch(pin);
  }

  /// Validate pattern format (at least 4 points)
  static bool isValidPattern(String pattern) {
    // Pattern should be sequence of numbers representing points
    return RegExp(r'^[0-9]{4,}$').hasMatch(pattern);
  }

  /// Validate password strength
  static bool isValidPassword(String password) {
    return password.length >= 4; // Basic validation for service purposes
  }

  /// Get security level based on lock type
  static String getSecurityLevel(String lockType) {
    switch (lockType.toLowerCase()) {
      case 'fingerprint':
      case 'face_unlock':
        return 'Tinggi';
      case 'pin':
      case 'password':
        return 'Sedang';
      case 'pattern':
        return 'Rendah';
      case 'none':
      default:
        return 'Tidak ada';
    }
  }
}
