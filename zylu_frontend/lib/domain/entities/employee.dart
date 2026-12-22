import 'employee_enums.dart';
import 'tenure_info.dart';

/// Core Employee domain entity with offline sync metadata.
class Employee {
  const Employee({
    required this.id,
    required this.employeeCode,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.designation,
    required this.department,
    required this.totalExperienceMonths,
    required this.relevantExperienceMonths,
    required this.joiningDate,
    required this.employmentStatus,
    required this.employmentType,
    required this.createdAt,
    required this.updatedAt,
    required this.tenure,
    this.photoUrl,
    this.phoneNumber,
    this.resignationDate,
    this.relievingDate,
    this.workLocation,
    this.workMode,
    this.notes,
    this.clientUpdatedAt,
    this.version = 1,
    this.deletedAt,
    this.syncStatus = SyncStatus.synced,
    this.pendingOperation = PendingOperation.none,
    this.retryCount = 0,
    this.nextRetryAt,
    this.lastError,
    this.validationErrors = const <String, String>{},
  });

  final String id;
  final String employeeCode;
  final String? photoUrl;
  final String firstName;
  final String lastName;
  final String email;
  final String? phoneNumber;
  final String designation;
  final String department;
  final int totalExperienceMonths;
  final int relevantExperienceMonths;
  final DateTime joiningDate;
  final DateTime? resignationDate;
  final DateTime? relievingDate;
  final EmploymentStatus employmentStatus;
  final EmploymentType employmentType;
  final String? workLocation;
  final WorkMode? workMode;
  final String? notes;
  final DateTime? clientUpdatedAt;
  final int version;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final TenureInfo tenure;

  final SyncStatus syncStatus;
  final PendingOperation pendingOperation;
  final int retryCount;
  final DateTime? nextRetryAt;
  final String? lastError;
  final Map<String, String> validationErrors;

  String get fullName => '$firstName $lastName'.trim();
  bool get isDeleted => deletedAt != null;
  bool get isHighlighted => tenure.isHighlighted;
  bool get needsSync => syncStatus.needsSync;

  String get initials {
    final first = firstName.isNotEmpty ? firstName[0] : '';
    final last = lastName.isNotEmpty ? lastName[0] : '';
    final combined = '$first$last'.toUpperCase();
    return combined.isEmpty ? '?' : combined;
  }

  Employee copyWith({
    String? id,
    String? employeeCode,
    String? photoUrl,
    bool clearPhotoUrl = false,
    String? firstName,
    String? lastName,
    String? email,
    String? phoneNumber,
    bool clearPhoneNumber = false,
    String? designation,
    String? department,
    int? totalExperienceMonths,
    int? relevantExperienceMonths,
    DateTime? joiningDate,
    DateTime? resignationDate,
    bool clearResignationDate = false,
    DateTime? relievingDate,
    bool clearRelievingDate = false,
    EmploymentStatus? employmentStatus,
    EmploymentType? employmentType,
    String? workLocation,
    bool clearWorkLocation = false,
    WorkMode? workMode,
    bool clearWorkMode = false,
    String? notes,
    bool clearNotes = false,
    DateTime? clientUpdatedAt,
    int? version,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
    TenureInfo? tenure,
    SyncStatus? syncStatus,
    PendingOperation? pendingOperation,
    int? retryCount,
    DateTime? nextRetryAt,
    bool clearNextRetryAt = false,
    String? lastError,
    bool clearLastError = false,
    Map<String, String>? validationErrors,
  }) => Employee(
    id: id ?? this.id,
    employeeCode: employeeCode ?? this.employeeCode,
    photoUrl: clearPhotoUrl ? null : (photoUrl ?? this.photoUrl),
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    email: email ?? this.email,
    phoneNumber: clearPhoneNumber ? null : (phoneNumber ?? this.phoneNumber),
    designation: designation ?? this.designation,
    department: department ?? this.department,
    totalExperienceMonths: totalExperienceMonths ?? this.totalExperienceMonths,
    relevantExperienceMonths:
        relevantExperienceMonths ?? this.relevantExperienceMonths,
    joiningDate: joiningDate ?? this.joiningDate,
    resignationDate: clearResignationDate
        ? null
        : (resignationDate ?? this.resignationDate),
    relievingDate: clearRelievingDate
        ? null
        : (relievingDate ?? this.relievingDate),
    employmentStatus: employmentStatus ?? this.employmentStatus,
    employmentType: employmentType ?? this.employmentType,
    workLocation: clearWorkLocation
        ? null
        : (workLocation ?? this.workLocation),
    workMode: clearWorkMode ? null : (workMode ?? this.workMode),
    notes: clearNotes ? null : (notes ?? this.notes),
    clientUpdatedAt: clientUpdatedAt ?? this.clientUpdatedAt,
    version: version ?? this.version,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    tenure: tenure ?? this.tenure,
    syncStatus: syncStatus ?? this.syncStatus,
    pendingOperation: pendingOperation ?? this.pendingOperation,
    retryCount: retryCount ?? this.retryCount,
    nextRetryAt: clearNextRetryAt ? null : (nextRetryAt ?? this.nextRetryAt),
    lastError: clearLastError ? null : (lastError ?? this.lastError),
    validationErrors: validationErrors ?? this.validationErrors,
  );
}
