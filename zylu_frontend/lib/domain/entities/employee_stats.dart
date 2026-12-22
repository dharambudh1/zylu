/// Aggregated directory KPIs used by the top dashboard strip.
class EmployeeStats {
  const EmployeeStats({
    required this.total,
    required this.active,
    required this.highlighted,
    required this.trashed,
    required this.veteranCount,
    required this.pillarCount,
    required this.legendCount,
    required this.departments,
  });

  static const EmployeeStats empty = EmployeeStats(
    total: 0,
    active: 0,
    highlighted: 0,
    trashed: 0,
    veteranCount: 0,
    pillarCount: 0,
    legendCount: 0,
    departments: <String>[],
  );

  final int total;
  final int active;
  final int highlighted;
  final int trashed;
  final int veteranCount;
  final int pillarCount;
  final int legendCount;
  final List<String> departments;
}
