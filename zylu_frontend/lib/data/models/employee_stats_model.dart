import '../../core/utils/json_parsers.dart';
import '../../domain/entities/employee_stats.dart';

/// Serialization model for `/api/v1/employees/stats`.
class EmployeeStatsModel extends EmployeeStats {
  const EmployeeStatsModel({
    required super.total,
    required super.active,
    required super.highlighted,
    required super.trashed,
    required super.veteranCount,
    required super.pillarCount,
    required super.legendCount,
    required super.departments,
  });

  factory EmployeeStatsModel.fromJson(Map<String, dynamic> json) {
    final tiers = JsonParsers.readMap(json['tiers']);

    return EmployeeStatsModel(
      total: JsonParsers.readInt(json, 'total'),
      active: JsonParsers.readInt(json, 'active'),
      highlighted: JsonParsers.readInt(json, 'highlighted'),
      trashed: JsonParsers.readInt(json, 'trashed'),
      veteranCount: JsonParsers.readInt(tiers, 'veteran'),
      pillarCount: JsonParsers.readInt(tiers, 'pillar'),
      legendCount: JsonParsers.readInt(tiers, 'legend'),
      departments: JsonParsers.readStringList(json['departments']),
    );
  }
}
