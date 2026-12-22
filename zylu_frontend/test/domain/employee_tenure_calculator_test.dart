import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_frontend/domain/entities/employee_enums.dart';
import 'package:zylu_frontend/domain/services/employee_tenure_calculator.dart';

void main() {
  const calc = EmployeeTenureCalculator();
  final asOf = DateTime.utc(2026, 12, 22);

  test('enforces exact 5-year threshold without rounding months', () {
    final under = calc.calculate(
      joiningDate: DateTime.utc(2021, 12, 23),
      status: EmploymentStatus.active,
      asOf: asOf,
    );
    final exact = calc.calculate(
      joiningDate: DateTime.utc(2021, 12, 22),
      status: EmploymentStatus.active,
      asOf: asOf,
    );
    final over = calc.calculate(
      joiningDate: DateTime.utc(2021, 12, 21),
      status: EmploymentStatus.active,
      asOf: asOf,
    );

    expect(under.isHighlighted, isFalse);
    expect(under.tier, TenureTier.established);
    expect(exact.isHighlighted, isFalse);
    expect(exact.experienceMonths, 60);
    expect(exact.tier, TenureTier.established);
    expect(over.isHighlighted, isTrue);
    expect(over.tier, TenureTier.veteran);
  });

  test('handles leap-year Feb 29 without overflow', () {
    final join = DateTime.utc(2020, 2, 29);
    final onAnniv = calc.calculate(
      joiningDate: join,
      status: EmploymentStatus.active,
      asOf: DateTime.utc(2025, 2, 28),
    );
    final dayAfter = calc.calculate(
      joiningDate: join,
      status: EmploymentStatus.active,
      asOf: DateTime.utc(2025, 3),
    );

    expect(onAnniv.isHighlighted, isFalse);
    expect(dayAfter.isHighlighted, isTrue);
    expect(dayAfter.tier, TenureTier.veteran);
  });

  test('handles ended relieving date, future date, and month borrow', () {
    final ended = calc.calculate(
      joiningDate: DateTime.utc(2018, 1, 31),
      status: EmploymentStatus.relieved,
      relievingDate: DateTime.utc(2021, 3, 10),
      asOf: asOf,
    );
    expect(ended.isHighlighted, isFalse);
    expect(ended.tier, TenureTier.none);
    expect(ended.years, 3);

    final future = calc.calculate(
      joiningDate: DateTime.utc(2028),
      status: EmploymentStatus.active,
      asOf: asOf,
    );
    expect(future.experienceMonths, 0);
    expect(future.totalDays, 0);
    expect(future.isHighlighted, isFalse);

    final legend = calc.calculate(
      joiningDate: DateTime.utc(2013),
      status: EmploymentStatus.active,
      asOf: asOf,
    );
    final pillar = calc.calculate(
      joiningDate: DateTime.utc(2017),
      status: EmploymentStatus.active,
      asOf: asOf,
    );
    final rising = calc.calculate(
      joiningDate: DateTime.utc(2025),
      status: EmploymentStatus.active,
      asOf: asOf,
    );
    final newcomer = calc.calculate(
      joiningDate: DateTime.utc(2026, 8),
      status: EmploymentStatus.active,
      asOf: asOf,
    );

    expect(legend.tier, TenureTier.legend);
    expect(legend.tier.hasTrophy, isTrue);
    expect(pillar.tier, TenureTier.pillar);
    expect(pillar.tier.hasTrophy, isTrue);
    expect(rising.tier, TenureTier.rising);
    expect(rising.tier.hasTrophy, isFalse);
    expect(newcomer.tier, TenureTier.none);
  });
}
