/// Status persisten (selaras dengan tipe Postgres `service_status`).
enum ServiceStatus {
  waiting,
  diagnosis,
  inProgress,
  pending,
  awaitingConfirmation,
  completed,
  cancelled,
  cannotRepair;

  /// Nilai disimpan di kolom Postgres `service_status`.
  String get dbValue {
    switch (this) {
      case ServiceStatus.waiting:
        return 'waiting';
      case ServiceStatus.diagnosis:
        return 'diagnosis';
      case ServiceStatus.inProgress:
        return 'in_progress';
      case ServiceStatus.pending:
        return 'pending';
      case ServiceStatus.awaitingConfirmation:
        return 'awaiting_confirmation';
      case ServiceStatus.completed:
        return 'completed';
      case ServiceStatus.cancelled:
        return 'cancelled';
      case ServiceStatus.cannotRepair:
        return 'cannot_repair';
    }
  }

  static ServiceStatus? tryParse(String? raw) {
    if (raw == null) return null;
    switch (raw) {
      case 'waiting':
        return ServiceStatus.waiting;
      case 'diagnosis':
        return ServiceStatus.diagnosis;
      case 'in_progress':
        return ServiceStatus.inProgress;
      case 'pending':
        return ServiceStatus.pending;
      case 'awaiting_confirmation':
        return ServiceStatus.awaitingConfirmation;
      case 'completed':
        return ServiceStatus.completed;
      case 'cancelled':
        return ServiceStatus.cancelled;
      case 'cannot_repair':
        return ServiceStatus.cannotRepair;
      default:
        return null;
    }
  }

  /// Filter chip / label UI Indonesia.
  static ServiceStatus? fromIndonesiaLabel(String label) {
    switch (label) {
      case 'Menunggu':
        return ServiceStatus.waiting;
      case 'Diagnosa':
        return ServiceStatus.diagnosis;
      case 'Proses':
        return ServiceStatus.inProgress;
      case 'Pending':
        return ServiceStatus.pending;
      case 'Menunggu konfirmasi':
        return ServiceStatus.awaitingConfirmation;
      case 'Selesai':
        return ServiceStatus.completed;
      case 'Dibatalkan':
        return ServiceStatus.cancelled;
      case 'Tidak bisa diperbaiki':
        return ServiceStatus.cannotRepair;
      default:
        return null;
    }
  }

  /// Label untuk UI (Indonesia).
  String get labelId {
    switch (this) {
      case ServiceStatus.waiting:
        return 'Menunggu';
      case ServiceStatus.diagnosis:
        return 'Diagnosa';
      case ServiceStatus.inProgress:
        return 'Proses';
      case ServiceStatus.pending:
        return 'Pending';
      case ServiceStatus.awaitingConfirmation:
        return 'Menunggu konfirmasi';
      case ServiceStatus.completed:
        return 'Selesai';
      case ServiceStatus.cancelled:
        return 'Dibatalkan';
      case ServiceStatus.cannotRepair:
        return 'Tidak bisa diperbaiki';
    }
  }
}
