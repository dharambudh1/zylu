import 'package:flutter/foundation.dart';

import '../../domain/entities/employee.dart';
import '../../domain/entities/paginated_result.dart';
import '../models/employee_model.dart';

/// Top-level isolate-safe parser invoked via [compute] so large API pages
/// never block UI frame rendering.
PaginatedResult<Employee> parseEmployeePageInBackground(
  Map<String, dynamic> body,
) {
  final rawItems = body['data'];
  final items = rawItems is List
      ? rawItems
            .whereType<Map<dynamic, dynamic>>()
            .map(
              (e) =>
                  e.map((k, v) => MapEntry<String, dynamic>(k.toString(), v)),
            )
            .map(EmployeeModel.fromApiJson)
            .toList()
      : <Employee>[];
  final meta = body['meta'] is Map<String, dynamic>
      ? body['meta'] as Map<String, dynamic>
      : body;

  return PaginatedResult<Employee>(
    items: items,
    currentPage: (meta['current_page'] as num?)?.toInt() ?? 1,
    lastPage: (meta['last_page'] as num?)?.toInt() ?? 1,
    perPage: (meta['per_page'] as num?)?.toInt() ?? items.length,
    total: (meta['total'] as num?)?.toInt() ?? items.length,
  );
}

/// Uses [compute] isolate automatically for larger payloads (>= 10 items) and
/// runs synchronously for tiny responses to avoid unnecessary isolate spawn cost.
Future<PaginatedResult<Employee>> decodeEmployeePage(
  Map<String, dynamic> body, {
  int isolateThreshold = 10,
}) async {
  final rawItems = body['data'];
  if (rawItems is List && rawItems.length >= isolateThreshold) {
    return compute<Map<String, dynamic>, PaginatedResult<Employee>>(
      parseEmployeePageInBackground,
      body,
    );
  }
  return parseEmployeePageInBackground(body);
}
