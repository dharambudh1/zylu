<?php

declare(strict_types=1);

namespace App\Services;

use App\DTOs\TenureResult;
use App\Enums\EmploymentStatus;
use App\Enums\TenureTier;
use Carbon\CarbonImmutable;

final readonly class TenureCalculator
{
    public function today(?string $timezone = null): CarbonImmutable
    {
        $tz = $timezone ?? config('zylu.timezone', 'Asia/Kolkata');

        return CarbonImmutable::now(is_string($tz) ? $tz : 'Asia/Kolkata')->startOfDay();
    }

    public function calculate(
        CarbonImmutable $joiningDate,
        EmploymentStatus $status,
        ?CarbonImmutable $relievingDate = null,
        ?CarbonImmutable $asOf = null,
    ): TenureResult {
        $joinDay = $joiningDate->startOfDay();
        $today = ($asOf ?? $this->today())->startOfDay();
        $endDay = ($status->isEnded() && $relievingDate !== null)
            ? $relievingDate->startOfDay()
            : $today;

        if ($endDay->lt($joinDay)) {
            return new TenureResult(0, 0, 0, 0, 0, false, TenureTier::None);
        }

        $diff = $joinDay->diff($endDay);
        $years = $diff->y;
        $months = $diff->m;
        $days = $diff->d;
        $totalDays = (int) $diff->days;
        $experienceMonths = ($years * 12) + $months;

        $isActive = $status === EmploymentStatus::Active;
        $isHighlighted = $isActive && $endDay->gt($joinDay->addYearsNoOverflow(5));
        $tier = $this->resolveTier($isActive, $joinDay, $endDay);

        return new TenureResult(
            experienceMonths: $experienceMonths,
            years: $years,
            months: $months,
            days: $days,
            totalDays: $totalDays,
            isHighlighted: $isHighlighted,
            tier: $tier,
        );
    }

    private function resolveTier(
        bool $isActive,
        CarbonImmutable $joinDay,
        CarbonImmutable $endDay,
    ): TenureTier {
        if (! $isActive) {
            return TenureTier::None;
        }
        if ($endDay->gt($joinDay->addYearsNoOverflow(12))) {
            return TenureTier::Legend;
        }
        if ($endDay->gt($joinDay->addYearsNoOverflow(8))) {
            return TenureTier::Pillar;
        }
        if ($endDay->gt($joinDay->addYearsNoOverflow(5))) {
            return TenureTier::Veteran;
        }
        if ($endDay->gte($joinDay->addYearsNoOverflow(3))) {
            return TenureTier::Established;
        }
        if ($endDay->gte($joinDay->addYearsNoOverflow(1))) {
            return TenureTier::Rising;
        }

        return TenureTier::None;
    }
}
