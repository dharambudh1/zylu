import 'employee_enums.dart';

/// Dynamically calculated tenure details (never persisted in backend DB).
class TenureInfo {
  const TenureInfo({
    required this.experienceMonths,
    required this.years,
    required this.months,
    required this.days,
    required this.totalDays,
    required this.isHighlighted,
    required this.tier,
  });

  final int experienceMonths;
  final int years;
  final int months;
  final int days;
  final int totalDays;
  final bool isHighlighted;
  final TenureTier tier;
}
