class PhoneUtils {
  PhoneUtils._();

  static String normalizeDigits(String raw) {
    return raw.replaceAll(RegExp(r'\D'), '');
  }

  /// true jika 8–15 digit (selaras constraint DB).
  static bool isValidIndonesiaLength(String digits) {
    return digits.length >= 8 && digits.length <= 15;
  }

  /// Format nomor untuk WhatsApp (e.g., 0812 -> 62812).
  static String formatForWhatsapp(String digits) {
    if (digits.startsWith('0')) {
      return '62${digits.substring(1)}';
    }
    if (digits.startsWith('8')) {
      return '62$digits';
    }
    return digits;
  }
}
