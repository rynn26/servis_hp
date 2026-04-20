/// Device lock types for security tracking
enum DeviceLockType {
  none,
  pin,
  pattern,
  password,
  fingerprint,
  faceUnlock;

  /// Nilai disimpan di kolom Postgres `device_lock_type`.
  String get dbValue {
    switch (this) {
      case DeviceLockType.none:
        return 'none';
      case DeviceLockType.pin:
        return 'pin';
      case DeviceLockType.pattern:
        return 'pattern';
      case DeviceLockType.password:
        return 'password';
      case DeviceLockType.fingerprint:
        return 'fingerprint';
      case DeviceLockType.faceUnlock:
        return 'face_unlock';
    }
  }

  static DeviceLockType? tryParse(String? raw) {
    if (raw == null) return null;
    switch (raw) {
      case 'none':
        return DeviceLockType.none;
      case 'pin':
        return DeviceLockType.pin;
      case 'pattern':
        return DeviceLockType.pattern;
      case 'password':
        return DeviceLockType.password;
      case 'fingerprint':
        return DeviceLockType.fingerprint;
      case 'face_unlock':
        return DeviceLockType.faceUnlock;
      default:
        return null;
    }
  }

  /// Label untuk UI (Indonesia).
  String get labelId {
    switch (this) {
      case DeviceLockType.none:
        return 'Tidak ada kunci';
      case DeviceLockType.pin:
        return 'PIN';
      case DeviceLockType.pattern:
        return 'Pola';
      case DeviceLockType.password:
        return 'Password';
      case DeviceLockType.fingerprint:
        return 'Sidik jari';
      case DeviceLockType.faceUnlock:
        return 'Wajah';
    }
  }

  /// Icon untuk UI.
  String get icon {
    switch (this) {
      case DeviceLockType.none:
        return 'unlock';
      case DeviceLockType.pin:
        return 'hash';
      case DeviceLockType.pattern:
        return 'grid-3x3';
      case DeviceLockType.password:
        return 'key';
      case DeviceLockType.fingerprint:
        return 'fingerprint';
      case DeviceLockType.faceUnlock:
        return 'user';
    }
  }
}
