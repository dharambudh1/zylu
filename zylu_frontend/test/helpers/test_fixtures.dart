import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:zylu_frontend/core/security/secure_token_store.dart';
import 'package:zylu_frontend/domain/entities/employee.dart';
import 'package:zylu_frontend/domain/entities/employee_enums.dart';
import 'package:zylu_frontend/domain/services/employee_tenure_calculator.dart';

class InMemoryTokenStore implements TokenStore {
  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> writeToken(String value) async {
    token = value;
  }

  @override
  Future<void> clearToken() async {
    token = null;
  }
}

typedef AdapterHandler = Future<ResponseBody> Function(RequestOptions options);

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.handler);

  final AdapterHandler handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handler(options);

  @override
  void close({bool force = false}) {}

  static ResponseBody jsonBody(
    Object data, {
    int statusCode = 200,
    Map<String, List<String>>? headers,
  }) => ResponseBody.fromString(
    jsonEncode(data),
    statusCode,
    headers: <String, List<String>>{
      Headers.contentTypeHeader: <String>['application/json'],
      ...?headers,
    },
  );
}

Employee buildTestEmployee({
  String id = 'emp-1',
  String code = 'ZYL-0001',
  String firstName = 'Asha',
  String lastName = 'Menon',
  String email = 'asha@zylu.local',
  String department = 'Engineering',
  String designation = 'Senior Engineer',
  EmploymentStatus status = EmploymentStatus.active,
  EmploymentType type = EmploymentType.fullTime,
  WorkMode? workMode = WorkMode.hybrid,
  DateTime? joiningDate,
  DateTime? relievingDate,
  DateTime? deletedAt,
  DateTime? updatedAt,
  SyncStatus syncStatus = SyncStatus.synced,
  PendingOperation pendingOperation = PendingOperation.none,
  int retryCount = 0,
  DateTime? nextRetryAt,
  String? photoUrl,
  String? notes,
  DateTime? asOf,
}) {
  final join = joiningDate ?? DateTime.utc(2020);
  final now = updatedAt ?? DateTime.utc(2026, 12, 22, 10);
  final tenure = const EmployeeTenureCalculator().calculate(
    joiningDate: join,
    status: status,
    relievingDate: relievingDate,
    asOf: asOf ?? DateTime.utc(2026, 12, 22),
  );
  return Employee(
    id: id,
    employeeCode: code,
    photoUrl: photoUrl,
    firstName: firstName,
    lastName: lastName,
    email: email,
    phoneNumber: '+919876543210',
    designation: designation,
    department: department,
    totalExperienceMonths: 96,
    relevantExperienceMonths: 84,
    joiningDate: join,
    relievingDate: relievingDate,
    employmentStatus: status,
    employmentType: type,
    workLocation: 'Bengaluru',
    workMode: workMode,
    notes: notes,
    clientUpdatedAt: now,
    createdAt: now,
    updatedAt: now,
    deletedAt: deletedAt,
    tenure: tenure,
    syncStatus: syncStatus,
    pendingOperation: pendingOperation,
    retryCount: retryCount,
    nextRetryAt: nextRetryAt,
  );
}

Map<String, dynamic> buildEmployeeJson(Employee e) => <String, dynamic>{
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
  'experience_in_current_company_months': e.tenure.experienceMonths,
  'tenure_breakdown': <String, dynamic>{
    'years': e.tenure.years,
    'months': e.tenure.months,
    'days': e.tenure.days,
    'total_days': e.tenure.totalDays,
  },
  'is_highlighted': e.tenure.isHighlighted,
  'tenure_tier': e.tenure.tier.apiValue,
  'joining_date':
      '${e.joiningDate.year}-${e.joiningDate.month.toString().padLeft(2, '0')}-${e.joiningDate.day.toString().padLeft(2, '0')}',
  'resignation_date': null,
  'relieving_date': null,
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
};
