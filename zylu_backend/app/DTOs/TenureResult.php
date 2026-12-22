<?php

declare(strict_types=1);

namespace App\DTOs;

use App\Enums\TenureTier;

final readonly class TenureResult
{
    public function __construct(
        public int $experienceMonths,
        public int $years,
        public int $months,
        public int $days,
        public int $totalDays,
        public bool $isHighlighted,
        public TenureTier $tier,
    ) {}

    /**
     * @return array{years: int, months: int, days: int, total_days: int}
     */
    public function toBreakdownArray(): array
    {
        return [
            'years' => $this->years,
            'months' => $this->months,
            'days' => $this->days,
            'total_days' => $this->totalDays,
        ];
    }
}
