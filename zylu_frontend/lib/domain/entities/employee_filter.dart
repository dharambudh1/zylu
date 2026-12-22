import 'employee_enums.dart';

enum EmployeeSortField {
  joiningDate('joining_date'),
  firstName('first_name'),
  lastName('last_name'),
  employeeCode('employee_code'),
  department('department'),
  totalExperienceMonths('total_experience_months'),
  updatedAt('updated_at'),
  createdAt('created_at');

  const EmployeeSortField(this.apiValue);
  final String apiValue;
}

enum TrashedMode {
  none('none'),
  only('only'),
  withTrashed('with');

  const TrashedMode(this.apiValue);
  final String apiValue;
}

/// Filter, search, sort, and pagination parameters shared across API & SQLite.
class EmployeeFilter {
  const EmployeeFilter({
    this.search = '',
    this.status,
    this.type,
    this.workMode,
    this.department,
    this.highlighted,
    this.tier,
    this.trashed = TrashedMode.none,
    this.sortBy = EmployeeSortField.updatedAt,
    this.ascending = false,
    this.page = 1,
    this.perPage = 15,
  });

  final String search;
  final EmploymentStatus? status;
  final EmploymentType? type;
  final WorkMode? workMode;
  final String? department;
  final bool? highlighted;
  final TenureTier? tier;
  final TrashedMode trashed;
  final EmployeeSortField sortBy;
  final bool ascending;
  final int page;
  final int perPage;

  int get activeFilterCount {
    var count = 0;
    if (status != null) count++;
    if (type != null) count++;
    if (workMode != null) count++;
    if (department != null && department!.isNotEmpty) count++;
    if (highlighted != null) count++;
    if (tier != null) count++;
    return count;
  }

  EmployeeFilter copyWith({
    String? search,
    EmploymentStatus? status,
    bool clearStatus = false,
    EmploymentType? type,
    bool clearType = false,
    WorkMode? workMode,
    bool clearWorkMode = false,
    String? department,
    bool clearDepartment = false,
    bool? highlighted,
    bool clearHighlighted = false,
    TenureTier? tier,
    bool clearTier = false,
    TrashedMode? trashed,
    EmployeeSortField? sortBy,
    bool? ascending,
    int? page,
    int? perPage,
  }) => EmployeeFilter(
    search: search ?? this.search,
    status: clearStatus ? null : (status ?? this.status),
    type: clearType ? null : (type ?? this.type),
    workMode: clearWorkMode ? null : (workMode ?? this.workMode),
    department: clearDepartment ? null : (department ?? this.department),
    highlighted: clearHighlighted ? null : (highlighted ?? this.highlighted),
    tier: clearTier ? null : (tier ?? this.tier),
    trashed: trashed ?? this.trashed,
    sortBy: sortBy ?? this.sortBy,
    ascending: ascending ?? this.ascending,
    page: page ?? this.page,
    perPage: perPage ?? this.perPage,
  );
}
