<?php

declare(strict_types=1);

use App\Enums\EmploymentStatus;
use App\Enums\TenureTier;
use App\Services\TenureCalculator;
use Carbon\CarbonImmutable;

it('calculates exact 5-year threshold without rounding months', function (): void {
    $calc = new TenureCalculator;
    $asOf = CarbonImmutable::parse('2026-12-22', 'Asia/Kolkata');

    // 5 years minus 1 day -> false, Established
    $under = $calc->calculate(
        CarbonImmutable::parse('2021-12-23', 'Asia/Kolkata'),
        EmploymentStatus::Active,
        asOf: $asOf,
    );
    expect($under->isHighlighted)->toBeFalse()
        ->and($under->tier)->toBe(TenureTier::Established);

    // Exactly 5 years -> false, Established
    $exact = $calc->calculate(
        CarbonImmutable::parse('2021-12-22', 'Asia/Kolkata'),
        EmploymentStatus::Active,
        asOf: $asOf,
    );
    expect($exact->isHighlighted)->toBeFalse()
        ->and($exact->experienceMonths)->toBe(60)
        ->and($exact->tier)->toBe(TenureTier::Established)
        ->and($exact->toBreakdownArray())->toBe([
            'years' => 5,
            'months' => 0,
            'days' => 0,
            'total_days' => 1826,
        ]);

    // 5 years plus 1 day -> true, Veteran
    $over = $calc->calculate(
        CarbonImmutable::parse('2021-12-21', 'Asia/Kolkata'),
        EmploymentStatus::Active,
        asOf: $asOf,
    );
    expect($over->isHighlighted)->toBeTrue()
        ->and($over->tier)->toBe(TenureTier::Veteran);
});

it('handles leap-year Feb 29 joining date without overflow', function (): void {
    $calc = new TenureCalculator;
    $join = CarbonImmutable::parse('2020-02-29', 'Asia/Kolkata');

    $onAnniversary = $calc->calculate(
        $join,
        EmploymentStatus::Active,
        asOf: CarbonImmutable::parse('2025-02-28', 'Asia/Kolkata'),
    );
    $dayAfter = $calc->calculate(
        $join,
        EmploymentStatus::Active,
        asOf: CarbonImmutable::parse('2025-03-01', 'Asia/Kolkata'),
    );

    expect($onAnniversary->isHighlighted)->toBeFalse()
        ->and($dayAfter->isHighlighted)->toBeTrue()
        ->and($dayAfter->tier)->toBe(TenureTier::Veteran);
});

it('uses relieving date for ended statuses and clamps future joining date', function (): void {
    $calc = new TenureCalculator;
    $asOf = CarbonImmutable::parse('2026-12-22', 'Asia/Kolkata');

    $ended = $calc->calculate(
        CarbonImmutable::parse('2018-01-01', 'Asia/Kolkata'),
        EmploymentStatus::Relieved,
        relievingDate: CarbonImmutable::parse('2021-01-01', 'Asia/Kolkata'),
        asOf: $asOf,
    );
    expect($ended->experienceMonths)->toBe(36)
        ->and($ended->isHighlighted)->toBeFalse()
        ->and($ended->tier)->toBe(TenureTier::None);

    $future = $calc->calculate(
        CarbonImmutable::parse('2027-06-01', 'Asia/Kolkata'),
        EmploymentStatus::Active,
        asOf: $asOf,
    );
    expect($future->experienceMonths)->toBe(0)
        ->and($future->totalDays)->toBe(0)
        ->and($future->isHighlighted)->toBeFalse()
        ->and($future->tier)->toBe(TenureTier::None);
});

it('classifies every active tenure tier including Pillar and Legend', function (): void {
    $calc = new TenureCalculator;
    $asOf = CarbonImmutable::parse('2026-12-22', 'Asia/Kolkata');

    expect($calc->calculate($asOf->subMonths(6), EmploymentStatus::Active, asOf: $asOf)->tier)->toBe(TenureTier::None)
        ->and($calc->calculate($asOf->subYearsNoOverflow(1), EmploymentStatus::Active, asOf: $asOf)->tier)->toBe(TenureTier::Rising)
        ->and($calc->calculate($asOf->subYearsNoOverflow(3), EmploymentStatus::Active, asOf: $asOf)->tier)->toBe(TenureTier::Established)
        ->and($calc->calculate($asOf->subYearsNoOverflow(6), EmploymentStatus::Active, asOf: $asOf)->tier)->toBe(TenureTier::Veteran)
        ->and($calc->calculate($asOf->subYearsNoOverflow(9), EmploymentStatus::Active, asOf: $asOf)->tier)->toBe(TenureTier::Pillar)
        ->and($calc->calculate($asOf->subYearsNoOverflow(13), EmploymentStatus::Active, asOf: $asOf)->tier)->toBe(TenureTier::Legend)
        ->and($calc->calculate($asOf->subYearsNoOverflow(13), EmploymentStatus::Inactive, asOf: $asOf)->isHighlighted)->toBeFalse()
        ->and($calc->calculate($asOf->subYearsNoOverflow(13), EmploymentStatus::ServingNoticePeriod, asOf: $asOf)->isHighlighted)->toBeFalse();
});
