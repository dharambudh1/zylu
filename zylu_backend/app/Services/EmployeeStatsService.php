<?php

declare(strict_types=1);

namespace App\Services;

use App\Enums\EmploymentStatus;
use App\Enums\TenureTier;
use App\Models\Employee;
use Carbon\CarbonImmutable;

final readonly class EmployeeStatsService
{
    public function __construct(
        private TenureCalculator $tenureCalculator,
        private EmployeeCacheService $cache,
    ) {}

    /**
     * @return array{
     *   total: int,
     *   active: int,
     *   highlighted: int,
     *   trashed: int,
     *   tiers: array{veteran: int, pillar: int, legend: int},
     *   departments: list<string>
     * }
     */
    public function compute(?CarbonImmutable $asOf = null): array
    {
        $today = ($asOf ?? $this->tenureCalculator->today())->startOfDay();

        return $this->cache->remember(
            'stats',
            $today->format('Y-m-d'),
            fn (): array => $this->aggregate($today),
        );
    }

    /**
     * @return array{
     *   total: int,
     *   active: int,
     *   highlighted: int,
     *   trashed: int,
     *   tiers: array{veteran: int, pillar: int, legend: int},
     *   departments: list<string>
     * }
     */
    private function aggregate(CarbonImmutable $today): array
    {
        $live = Employee::query()->get(['employment_status', 'joining_date', 'relieving_date', 'department']);
        $trashedCount = Employee::onlyTrashed()->count();

        $active = 0;
        $highlighted = 0;
        $veteran = 0;
        $pillar = 0;
        $legend = 0;
        $departments = [];

        foreach ($live as $emp) {
            $departments[$emp->department] = $emp->department;
            if ($emp->employment_status === EmploymentStatus::Active) {
                $active++;
            }
            $tenure = $this->tenureCalculator->calculate(
                joiningDate: $emp->joining_date,
                status: $emp->employment_status,
                relievingDate: $emp->relieving_date,
                asOf: $today,
            );
            if ($tenure->isHighlighted) {
                $highlighted++;
            }
            match ($tenure->tier) {
                TenureTier::Veteran => $veteran++,
                TenureTier::Pillar => $pillar++,
                TenureTier::Legend => $legend++,
                default => null,
            };
        }

        $deptList = array_values($departments);
        sort($deptList);

        return [
            'total' => $live->count(),
            'active' => $active,
            'highlighted' => $highlighted,
            'trashed' => $trashedCount,
            'tiers' => [
                'veteran' => $veteran,
                'pillar' => $pillar,
                'legend' => $legend,
            ],
            'departments' => $deptList,
        ];
    }
}
