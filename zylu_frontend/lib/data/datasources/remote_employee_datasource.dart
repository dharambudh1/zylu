import 'package:dio/dio.dart';

import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../domain/entities/employee.dart';
import '../../domain/entities/employee_filter.dart';
import '../../domain/entities/paginated_result.dart';
import '../models/employee_json_isolate.dart';
import '../models/employee_model.dart';
import '../models/employee_stats_model.dart';

/// Remote REST datasource communicating with Laravel `/api/v1/employees`.
class RemoteEmployeeDataSource {
  const RemoteEmployeeDataSource(this._client);

  final ApiClient _client;

  Future<PaginatedResult<Employee>> listEmployees(
    EmployeeFilter filter, {
    String? updatedSince,
  }) async {
    try {
      final response = await _client.raw.get<Map<String, dynamic>>(
        ApiEndpoints.employees,
        queryParameters: <String, dynamic>{
          if (filter.search.trim().isNotEmpty) 'search': filter.search.trim(),
          if (filter.status != null) 'status': filter.status!.apiValue,
          if (filter.type != null) 'type': filter.type!.apiValue,
          if (filter.workMode != null) 'work_mode': filter.workMode!.apiValue,
          if (filter.department != null && filter.department!.isNotEmpty)
            'department': filter.department,
          if (filter.highlighted != null)
            'highlighted': filter.highlighted! ? 'true' : 'false',
          if (filter.tier != null) 'tier': filter.tier!.apiValue,
          'trashed': filter.trashed.apiValue,
          'sort_by': filter.sortBy.apiValue,
          'sort_dir': filter.ascending ? 'asc' : 'desc',
          'page': filter.page,
          'per_page': filter.perPage,
          if (updatedSince != null && updatedSince.isNotEmpty)
            'updated_since': updatedSince,
        },
      );
      return await decodeEmployeePage(response.data!);
    } on DioException catch (error) {
      throw ApiClient.mapDioError(error);
    }
  }

  Future<Employee> fetchById(String id, {bool withTrashed = true}) async {
    try {
      final response = await _client.raw.get<Map<String, dynamic>>(
        ApiEndpoints.employeeById(id),
        queryParameters: <String, dynamic>{if (withTrashed) 'with_trashed': 1},
      );
      final data =
          (response.data!['data'] as Map<String, dynamic>?) ?? response.data!;
      return EmployeeModel.fromApiJson(data);
    } on DioException catch (error) {
      throw ApiClient.mapDioError(error);
    }
  }

  Future<EmployeeStatsModel> fetchStats() async {
    try {
      final response = await _client.raw.get<Map<String, dynamic>>(
        ApiEndpoints.employeeStats,
      );
      final data =
          (response.data!['data'] as Map<String, dynamic>?) ?? response.data!;
      return EmployeeStatsModel.fromJson(data);
    } on DioException catch (error) {
      throw ApiClient.mapDioError(error);
    }
  }

  Future<Employee> create(Employee employee) async {
    try {
      final response = await _client.raw.post<Map<String, dynamic>>(
        ApiEndpoints.employees,
        data: EmployeeModel.toApiPayload(employee),
      );
      final data =
          (response.data!['data'] as Map<String, dynamic>?) ?? response.data!;
      return EmployeeModel.fromApiJson(data);
    } on DioException catch (error) {
      throw ApiClient.mapDioError(error);
    }
  }

  Future<Employee> update(Employee employee) async {
    try {
      final response = await _client.raw.put<Map<String, dynamic>>(
        ApiEndpoints.employeeById(employee.id),
        data: EmployeeModel.toApiPayload(employee, includeId: false),
      );
      final data =
          (response.data!['data'] as Map<String, dynamic>?) ?? response.data!;
      return EmployeeModel.fromApiJson(data);
    } on DioException catch (error) {
      throw ApiClient.mapDioError(error);
    }
  }

  Future<Employee> softDelete(String id) async {
    try {
      final response = await _client.raw.delete<Map<String, dynamic>>(
        ApiEndpoints.employeeById(id),
      );
      final data =
          (response.data!['data'] as Map<String, dynamic>?) ?? response.data!;
      return EmployeeModel.fromApiJson(data);
    } on DioException catch (error) {
      throw ApiClient.mapDioError(error);
    }
  }

  Future<Employee> restore(String id) async {
    try {
      final response = await _client.raw.post<Map<String, dynamic>>(
        ApiEndpoints.restoreEmployee(id),
      );
      final data =
          (response.data!['data'] as Map<String, dynamic>?) ?? response.data!;
      return EmployeeModel.fromApiJson(data);
    } on DioException catch (error) {
      throw ApiClient.mapDioError(error);
    }
  }

  Future<void> forceDelete(String id) async {
    try {
      await _client.raw.delete<void>(ApiEndpoints.forceDeleteEmployee(id));
    } on DioException catch (error) {
      throw ApiClient.mapDioError(error);
    }
  }
}
