/// Backed-style enums mirroring the Laravel backend contract.
enum EmploymentStatus {
  active('active'),
  inactive('inactive'),
  servingNoticePeriod('serving_notice_period'),
  relieved('relieved'),
  terminated('terminated'),
  retired('retired');

  const EmploymentStatus(this.apiValue);
  final String apiValue;

  bool get isEnded =>
      this == EmploymentStatus.relieved ||
      this == EmploymentStatus.terminated ||
      this == EmploymentStatus.retired;

  static EmploymentStatus fromApi(String raw) => EmploymentStatus.values
      .firstWhere((e) => e.apiValue == raw, orElse: () => active);
}

enum EmploymentType {
  fullTime('full_time'),
  partTime('part_time'),
  contractual('contractual'),
  intern('intern'),
  consultant('consultant'),
  freelancer('freelancer');

  const EmploymentType(this.apiValue);
  final String apiValue;

  static EmploymentType fromApi(String raw) => EmploymentType.values.firstWhere(
    (e) => e.apiValue == raw,
    orElse: () => fullTime,
  );
}

enum WorkMode {
  onsite('onsite'),
  remote('remote'),
  hybrid('hybrid');

  const WorkMode(this.apiValue);
  final String apiValue;

  static WorkMode? tryFromApi(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final mode in WorkMode.values) {
      if (mode.apiValue == raw) return mode;
    }
    return null;
  }
}

enum TenureTier {
  none('none'),
  rising('rising'),
  established('established'),
  veteran('veteran'),
  pillar('pillar'),
  legend('legend');

  const TenureTier(this.apiValue);
  final String apiValue;

  bool get hasTrophy =>
      this == TenureTier.veteran ||
      this == TenureTier.pillar ||
      this == TenureTier.legend;

  static TenureTier fromApi(String raw) => TenureTier.values.firstWhere(
    (e) => e.apiValue == raw,
    orElse: () => none,
  );
}

enum SyncStatus {
  synced('synced'),
  pending('pending'),
  syncing('syncing'),
  failed('failed'),
  needsAttention('needs_attention');

  const SyncStatus(this.apiValue);
  final String apiValue;

  bool get needsSync => this != SyncStatus.synced;

  static SyncStatus fromApi(String raw) => SyncStatus.values.firstWhere(
    (e) => e.apiValue == raw,
    orElse: () => synced,
  );
}

enum PendingOperation {
  none('none'),
  create('create'),
  update('update'),
  softDelete('soft_delete'),
  restore('restore'),
  forceDelete('force_delete');

  const PendingOperation(this.apiValue);
  final String apiValue;

  static PendingOperation fromApi(String raw) => PendingOperation.values
      .firstWhere((e) => e.apiValue == raw, orElse: () => none);
}
