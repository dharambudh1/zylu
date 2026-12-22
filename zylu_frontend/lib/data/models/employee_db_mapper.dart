import 'dart:convert';

import '../../core/utils/date_formatter.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/employee_enums.dart';
import '../../domain/services/employee_tenure_calculator.dart';

/// SQLite row serialization/deserialization helpers for [Employee].
class EmployeeDbMapper {
  EmployeeDbMapper._();

  static const EmployeeTenureCalculator _calc = EmployeeTenureCalculator();

  static Map<String, Object?> toDbRow(Employee e) => <String, Object?>{
    'id': e.id,
    'employee_code': e.employeeCode,
    'photo_url': e.photoUrl,
    'first_name': e.firstName,
    'last_name': e.lastName,
    'email': e.email,
    'phone_number': e.phoneNumber,
    'designation': e.designation,
    'department': e.department,
    'total_experience_months': e.totalExperienceMonths,
    'relevant_experience_months': e.relevantExperienceMonths,
    'joining_date': DateFormatter.toApiDate(e.joiningDate),
    'resignation_date': e.resignationDate == null
        ? null
        : DateFormatter.toApiDate(e.resignationDate!),
    'relieving_date': e.relievingDate == null
        ? null
        : DateFormatter.toApiDate(e.relievingDate!),
    'employment_status': e.employmentStatus.apiValue,
    'employment_type': e.employmentType.apiValue,
    'work_location': e.workLocation,
    'work_mode': e.workMode?.apiValue,
    'notes': e.notes,
    'client_updated_at': e.clientUpdatedAt?.toUtc().toIso8601String(),
    'version': e.version,
    'created_at': e.createdAt.toUtc().toIso8601String(),
    'updated_at': e.updatedAt.toUtc().toIso8601String(),
    'deleted_at': e.deletedAt?.toUtc().toIso8601String(),
    'sync_status': e.syncStatus.apiValue,
    'pending_operation': e.pendingOperation.apiValue,
    'retry_count': e.retryCount,
    'next_retry_at': e.nextRetryAt?.toUtc().toIso8601String(),
    'last_error': e.lastError,
    'validation_errors': e.validationErrors.isEmpty
        ? null
        : jsonEncode(e.validationErrors),
  };

  static Employee fromDbRow(Map<String, Object?> row, {DateTime? asOf}) {
    final status = EmploymentStatus.fromApi(
      (row['employment_status'] as String?) ?? 'active',
    );
    final joining = DateFormatter.parseDateOnly(row['joining_date']! as String);
    final relievingStr = row['relieving_date'] as String?;
    final relieving = (relievingStr != null && relievingStr.isNotEmpty)
        ? DateFormatter.parseDateOnly(relievingStr)
        : null;
    final resignationStr = row['resignation_date'] as String?;
    final resignation = (resignationStr != null && resignationStr.isNotEmpty)
        ? DateFormatter.parseDateOnly(resignationStr)
        : null;
    final rawValidation = row['validation_errors'] as String?;
    final validation = <String, String>{};
    if (rawValidation != null && rawValidation.isNotEmpty) {
      final decoded = jsonDecode(rawValidation) as Map<String, dynamic>;
      decoded.forEach((k, v) => validation[k] = v.toString());
    }
    return Employee(
      id: row['id']! as String,
      employeeCode: row['employee_code']! as String,
      photoUrl: row['photo_url'] as String?,
      firstName: row['first_name']! as String,
      lastName: row['last_name']! as String,
      email: row['email']! as String,
      phoneNumber: row['phone_number'] as String?,
      designation: row['designation']! as String,
      department: row['department']! as String,
      totalExperienceMonths: row['total_experience_months']! as int,
      relevantExperienceMonths: row['relevant_experience_months']! as int,
      joiningDate: joining,
      resignationDate: resignation,
      relievingDate: relieving,
      employmentStatus: status,
      employmentType: EmploymentType.fromApi(row['employment_type']! as String),
      workLocation: row['work_location'] as String?,
      workMode: WorkMode.tryFromApi(row['work_mode'] as String?),
      notes: row['notes'] as String?,
      clientUpdatedAt: DateFormatter.tryParseDateTime(row['client_updated_at']),
      version: (row['version'] as int?) ?? 1,
      createdAt: DateFormatter.tryParseDateTime(row['created_at'])!,
      updatedAt: DateFormatter.tryParseDateTime(row['updated_at'])!,
      deletedAt: DateFormatter.tryParseDateTime(row['deleted_at']),
      tenure: _calc.calculate(
        joiningDate: joining,
        status: status,
        relievingDate: relieving,
        asOf: asOf,
      ),
      syncStatus: SyncStatus.fromApi(
        (row['sync_status'] as String?) ?? 'synced',
      ),
      pendingOperation: PendingOperation.fromApi(
        (row['pending_operation'] as String?) ?? 'none',
      ),
      retryCount: (row['retry_count'] as int?) ?? 0,
      nextRetryAt: DateFormatter.tryParseDateTime(row['next_retry_at']),
      lastError: row['last_error'] as String?,
      validationErrors: validation,
    );
  }
}
