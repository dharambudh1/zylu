import '../entities/employee_enums.dart';
import '../entities/tenure_info.dart';

/// Pure-Dart mirror of the backend `TenureCalculator` for offline reads.
///
/// Uses calendar-date arithmetic (no rounded months) and leap-year-safe
/// `addYearsNoOverflow`:
/// - `2020-02-29` + 5 yrs = `2025-02-28` -> false on `2025-02-28`, true on `2025-03-01`.
/// - `2021-12-22` + 5 yrs = `2026-12-22` -> false on `2026-12-22`, true on `2026-12-23`.
class EmployeeTenureCalculator {
  const EmployeeTenureCalculator();

  TenureInfo calculate({
    required DateTime joiningDate,
    required EmploymentStatus status,
    DateTime? relievingDate,
    DateTime? asOf,
  }) {
    final joinDay = _dateOnly(joiningDate);
    final today = _dateOnly(asOf ?? DateTime.now());
    final endDay = (status.isEnded && relievingDate != null)
        ? _dateOnly(relievingDate)
        : today;

    if (endDay.isBefore(joinDay)) {
      return const TenureInfo(
        experienceMonths: 0,
        years: 0,
        months: 0,
        days: 0,
        totalDays: 0,
        isHighlighted: false,
        tier: TenureTier.none,
      );
    }

    final totalDays = endDay.difference(joinDay).inDays;
    final breakdown = _diffYmd(joinDay, endDay);
    final experienceMonths = (breakdown.years * 12) + breakdown.months;
    final isActive = status == EmploymentStatus.active;
    final isHighlighted =
        isActive && endDay.isAfter(_addYearsNoOverflow(joinDay, 5));
    final tier = _resolveTier(
      isActive: isActive,
      joinDay: joinDay,
      endDay: endDay,
    );

    return TenureInfo(
      experienceMonths: experienceMonths,
      years: breakdown.years,
      months: breakdown.months,
      days: breakdown.days,
      totalDays: totalDays,
      isHighlighted: isHighlighted,
      tier: tier,
    );
  }

  static DateTime dateOnly(DateTime d) => _dateOnly(d);

  static DateTime _dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  static DateTime addYearsNoOverflow(DateTime date, int years) =>
      _addYearsNoOverflow(date, years);

  static DateTime _addYearsNoOverflow(DateTime date, int years) {
    final targetYear = date.year + years;
    final maxDay = DateTime.utc(targetYear, date.month + 1, 0).day;
    final clampedDay = date.day > maxDay ? maxDay : date.day;
    return DateTime.utc(targetYear, date.month, clampedDay);
  }

  static TenureTier _resolveTier({
    required bool isActive,
    required DateTime joinDay,
    required DateTime endDay,
  }) {
    if (!isActive) return TenureTier.none;
    if (endDay.isAfter(_addYearsNoOverflow(joinDay, 12))) {
      return TenureTier.legend;
    }
    if (endDay.isAfter(_addYearsNoOverflow(joinDay, 8))) {
      return TenureTier.pillar;
    }
    if (endDay.isAfter(_addYearsNoOverflow(joinDay, 5))) {
      return TenureTier.veteran;
    }
    if (!endDay.isBefore(_addYearsNoOverflow(joinDay, 3))) {
      return TenureTier.established;
    }
    if (!endDay.isBefore(_addYearsNoOverflow(joinDay, 1))) {
      return TenureTier.rising;
    }
    return TenureTier.none;
  }

  static ({int years, int months, int days}) _diffYmd(
    DateTime start,
    DateTime end,
  ) {
    var years = end.year - start.year;
    var months = end.month - start.month;
    var days = end.day - start.day;

    if (days < 0) {
      final prevMonthDays = DateTime.utc(end.year, end.month, 0).day;
      days += prevMonthDays;
      months -= 1;
    }
    if (months < 0) {
      months += 12;
      years -= 1;
    }
    return (years: years, months: months, days: days);
  }
}
