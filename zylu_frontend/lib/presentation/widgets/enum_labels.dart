import '../../domain/entities/employee_enums.dart';

/// Readable display labels for employee enums.
class EnumLabels {
  EnumLabels._();

  static String status(EmploymentStatus s) => switch (s) {
    EmploymentStatus.active => 'Active',
    EmploymentStatus.inactive => 'Inactive',
    EmploymentStatus.servingNoticePeriod => 'Serving Notice',
    EmploymentStatus.relieved => 'Relieved',
    EmploymentStatus.terminated => 'Terminated',
    EmploymentStatus.retired => 'Retired',
  };

  static String type(EmploymentType t) => switch (t) {
    EmploymentType.fullTime => 'Full-time',
    EmploymentType.partTime => 'Part-time',
    EmploymentType.contractual => 'Contractual',
    EmploymentType.intern => 'Intern',
    EmploymentType.consultant => 'Consultant',
    EmploymentType.freelancer => 'Freelancer',
  };

  static String workMode(WorkMode m) => switch (m) {
    WorkMode.onsite => 'Onsite',
    WorkMode.remote => 'Remote',
    WorkMode.hybrid => 'Hybrid',
  };
}
