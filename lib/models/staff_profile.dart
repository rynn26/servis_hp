class StaffProfile {
  const StaffProfile({
    required this.id,
    required this.displayName,
    required this.role,
  });

  final String id;
  final String displayName;

  /// owner | admin | technician | monitor
  final String role;

  bool get isAdminOrOwner => role == 'admin' || role == 'owner';

  /// Label peran untuk widget yang sudah ada: Admin | Teknisi | Monitoring
  String get uiRole {
    if (isAdminOrOwner) return 'Admin';
    if (role == 'monitor') return 'Monitoring';
    return 'Teknisi';
  }

  bool matchesLoginTab(String tab) {
    switch (tab) {
      case 'Admin':
        return isAdminOrOwner;
      case 'Teknisi':
        return role == 'technician';
      case 'Monitoring':
        return role == 'monitor';
      default:
        return false;
    }
  }

  factory StaffProfile.fromMap(Map<String, dynamic> m) {
    return StaffProfile(
      id: m['id'] as String,
      displayName: (m['display_name'] as String?) ?? '',
      role: (m['role'] as String?) ?? 'technician',
    );
  }
}
