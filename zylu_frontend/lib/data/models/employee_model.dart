import '../../core/utils/date_formatter.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/employee_enums.dart';
import '../../domain/entities/tenure_info.dart';
import '../../domain/services/employee_tenure_calculator.dart';
import 'employee_db_mapper.dart';

/// Bidirectional mapper for Laravel API JSON and local SQLite rows.
class EmployeeModel {
  EmployeeModel._();

  static const EmployeeTenureCalculator _calc = EmployeeTenureCalculator();

  static Employee fromApiJson(Map<String, dynamic> json, {DateTime? asOf}) {
    final status = EmploymentStatus.fromApi(
      (json['employment_status'] as String?) ?? 'active',
    );
    final joiningDate = DateFormatter.parseDateOnly(
      json['joining_date'] as String,
    );
    final relievingRaw = json['relieving_date'] as String?;
    final relievingDate = (relievingRaw != null && relievingRaw.isNotEmpty)
        ? DateFormatter.parseDateOnly(relievingRaw)
        : null;
    final resignationRaw = json['resignation_date'] as String?;
    final resignationDate =
        (resignationRaw != null && resignationRaw.isNotEmpty)
        ? DateFormatter.parseDateOnly(resignationRaw)
        : null;
    final now = DateTime.now().toUtc();

    return Employee(
      id: json['id'].toString(),
      employeeCode: (json['employee_code'] as String?) ?? '',
      photoUrl: json['photo_url'] as String?,
      firstName: (json['first_name'] as String?) ?? '',
      lastName: (json['last_name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      phoneNumber: json['phone_number'] as String?,
      designation: (json['designation'] as String?) ?? '',
      department: (json['department'] as String?) ?? '',
      totalExperienceMonths:
          (json['total_experience_months'] as num?)?.toInt() ?? 0,
      relevantExperienceMonths:
          (json['relevant_experience_months'] as num?)?.toInt() ?? 0,
      joiningDate: joiningDate,
      resignationDate: resignationDate,
      relievingDate: relievingDate,
      employmentStatus: status,
      employmentType: EmploymentType.fromApi(
        (json['employment_type'] as String?) ?? 'full_time',
      ),
      workLocation: json['work_location'] as String?,
      workMode: WorkMode.tryFromApi(json['work_mode'] as String?),
      notes: json['notes'] as String?,
      clientUpdatedAt: DateFormatter.tryParseDateTime(
        json['client_updated_at'],
      ),
      version: (json['version'] as num?)?.toInt() ?? 1,
      createdAt: DateFormatter.tryParseDateTime(json['created_at']) ?? now,
      updatedAt: DateFormatter.tryParseDateTime(json['updated_at']) ?? now,
      deletedAt: DateFormatter.tryParseDateTime(json['deleted_at']),
      tenure: _parseTenure(
        json: json,
        joiningDate: joiningDate,
        status: status,
        relievingDate: relievingDate,
        asOf: asOf,
      ),
    );
  }

  static TenureInfo _parseTenure({
    required Map<String, dynamic> json,
    required DateTime joiningDate,
    required EmploymentStatus status,
    DateTime? relievingDate,
    DateTime? asOf,
  }) {
    final breakdown = json['tenure_breakdown'];
    if (breakdown is Map<String, dynamic> && json['is_highlighted'] is bool) {
      return TenureInfo(
        experienceMonths:
            (json['experience_in_current_company_months'] as num?)?.toInt() ??
            0,
        years: (breakdown['years'] as num?)?.toInt() ?? 0,
        months: (breakdown['months'] as num?)?.toInt() ?? 0,
        days: (breakdown['days'] as num?)?.toInt() ?? 0,
        totalDays: (breakdown['total_days'] as num?)?.toInt() ?? 0,
        isHighlighted: json['is_highlighted'] as bool,
        tier: TenureTier.fromApi((json['tenure_tier'] as String?) ?? 'none'),
      );
    }
    return _calc.calculate(
      joiningDate: joiningDate,
      status: status,
      relievingDate: relievingDate,
      asOf: asOf,
    );
  }

  static Map<String, dynamic> toApiPayload(
    Employee employee, {
    bool includeId = true,
  }) => <String, dynamic>{
    if (includeId) 'id': employee.id,
    'employee_code': employee.employeeCode.trim().toUpperCase(),
    'photo_url': _emptyToNull(employee.photoUrl),
    'first_name': employee.firstName.trim(),
    'last_name': employee.lastName.trim(),
    'email': employee.email.trim().toLowerCase(),
    'phone_number': _emptyToNull(employee.phoneNumber),
    'designation': employee.designation.trim(),
    'department': employee.department.trim(),
    'total_experience_months': employee.totalExperienceMonths,
    'relevant_experience_months': employee.relevantExperienceMonths,
    'joining_date': DateFormatter.toApiDate(employee.joiningDate),
    'resignation_date': employee.resignationDate == null
        ? null
        : DateFormatter.toApiDate(employee.resignationDate!),
    'relieving_date': employee.relievingDate == null
        ? null
        : DateFormatter.toApiDate(employee.relievingDate!),
    'employment_status': employee.employmentStatus.apiValue,
    'employment_type': employee.employmentType.apiValue,
    'work_location': _emptyToNull(employee.workLocation),
    'work_mode': employee.workMode?.apiValue,
    'notes': _emptyToNull(employee.notes),
    'client_updated_at': (employee.clientUpdatedAt ?? employee.updatedAt)
        .toUtc()
        .toIso8601String(),
  };

  static Map<String, Object?> toDbRow(Employee e) =>
      EmployeeDbMapper.toDbRow(e);

  static Employee fromDbRow(Map<String, Object?> row, {DateTime? asOf}) =>
      EmployeeDbMapper.fromDbRow(row, asOf: asOf);

  static String? _emptyToNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
