<?php

declare(strict_types=1);

namespace App\Services;

use App\DTOs\EmployeeFilterParams;
use App\Enums\EmploymentStatus;
use App\Enums\TenureTier;
use App\Models\Employee;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Builder;

final readonly class EmployeeQueryBuilder
{
    private const array SORTABLE_COLUMNS = [
        'joining_date',
        'first_name',
        'last_name',
        'employee_code',
        'department',
        'total_experience_months',
        'updated_at',
        'created_at',
    ];

    public function __construct(private TenureCalculator $tenureCalculator) {}

    /**
     * @return Builder<Employee>
     */
    public function build(EmployeeFilterParams $params, ?CarbonImmutable $asOf = null): Builder
    {
        $query = Employee::query();
        $today = ($asOf ?? $this->tenureCalculator->today())->startOfDay();

        $this->applyTrashed($query, $params->trashed);
        $this->applySearch($query, $params->search);
        $this->applyFacetFilters($query, $params);
        $this->applyHighlightedFilter($query, $params->highlighted, $today);
        $this->applyTierFilter($query, $params->tier, $today);
        $this->applyUpdatedSince($query, $params->updatedSince);

        $sortBy = in_array($params->sortBy, self::SORTABLE_COLUMNS, true)
            ? $params->sortBy
            : 'updated_at';
        $sortDir = strtolower($params->sortDir) === 'asc' ? 'asc' : 'desc';

        return $query->orderBy($sortBy, $sortDir);
    }

    /**
     * @param Builder<Employee> $query
     */
    private function applyTrashed(Builder $query, string $trashed): void
    {
        if ($trashed === 'only') {
            $query->onlyTrashed();
        } elseif ($trashed === 'with') {
            $query->withTrashed();
        }
    }

    /**
     * @param Builder<Employee> $query
     */
    private function applySearch(Builder $query, ?string $search): void
    {
        $term = $search !== null ? trim($search) : '';
        if ($term === '') {
            return;
        }
        $like = '%'.strtolower($term).'%';
        $query->where(static function (Builder $sub) use ($like): void {
            $sub->whereRaw('LOWER(first_name) LIKE ?', [$like])
                ->orWhereRaw('LOWER(last_name) LIKE ?', [$like])
                ->orWhereRaw("LOWER(first_name || ' ' || last_name) LIKE ?", [$like])
                ->orWhereRaw('LOWER(email) LIKE ?', [$like])
                ->orWhereRaw('LOWER(employee_code) LIKE ?', [$like])
                ->orWhereRaw('LOWER(designation) LIKE ?', [$like])
                ->orWhereRaw('LOWER(department) LIKE ?', [$like])
                ->orWhereRaw("LOWER(COALESCE(work_location, '')) LIKE ?", [$like]);
        });
    }

    /**
     * @param Builder<Employee> $query
     */
    private function applyFacetFilters(Builder $query, EmployeeFilterParams $params): void
    {
        if ($params->statuses !== []) {
            $query->whereIn('employment_status', $params->statuses);
        }
        if ($params->types !== []) {
            $query->whereIn('employment_type', $params->types);
        }
        if ($params->workModes !== []) {
            $query->whereIn('work_mode', $params->workModes);
        }
        if ($params->department !== null && trim($params->department) !== '') {
            $query->whereRaw('LOWER(department) = ?', [strtolower(trim($params->department))]);
        }
    }

    /**
     * @param Builder<Employee> $query
     */
    private function applyHighlightedFilter(
        Builder $query,
        ?bool $highlighted,
        CarbonImmutable $today,
    ): void {
        if ($highlighted === null) {
            return;
        }
        $cutoff = $today->subYearsNoOverflow(5)->format('Y-m-d');
        if ($highlighted) {
            $query->where('employment_status', EmploymentStatus::Active->value)
                ->whereDate('joining_date', '<', $cutoff);
        } else {
            $query->where(static function (Builder $sub) use ($cutoff): void {
                $sub->where('employment_status', '!=', EmploymentStatus::Active->value)
                    ->orWhereDate('joining_date', '>=', $cutoff);
            });
        }
    }

    /**
     * @param Builder<Employee> $query
     */
    private function applyTierFilter(
        Builder $query,
        ?string $tier,
        CarbonImmutable $today,
    ): void {
        if ($tier === null || $tier === '') {
            return;
        }
        $d1 = $today->subYearsNoOverflow(1)->format('Y-m-d');
        $d3 = $today->subYearsNoOverflow(3)->format('Y-m-d');
        $d5 = $today->subYearsNoOverflow(5)->format('Y-m-d');
        $d8 = $today->subYearsNoOverflow(8)->format('Y-m-d');
        $d12 = $today->subYearsNoOverflow(12)->format('Y-m-d');
        $active = EmploymentStatus::Active->value;

        match ($tier) {
            TenureTier::Legend->value => $query->where('employment_status', $active)->whereDate('joining_date', '<', $d12),
            TenureTier::Pillar->value => $query->where('employment_status', $active)->whereDate('joining_date', '<', $d8)->whereDate('joining_date', '>=', $d12),
            TenureTier::Veteran->value => $query->where('employment_status', $active)->whereDate('joining_date', '<', $d5)->whereDate('joining_date', '>=', $d8),
            TenureTier::Established->value => $query->where('employment_status', $active)->whereDate('joining_date', '<=', $d3)->whereDate('joining_date', '>=', $d5),
            TenureTier::Rising->value => $query->where('employment_status', $active)->whereDate('joining_date', '<=', $d1)->whereDate('joining_date', '>', $d3),
            TenureTier::None->value => $query->where(static function (Builder $sub) use ($active, $d1): void {
                $sub->where('employment_status', '!=', $active)->orWhereDate('joining_date', '>', $d1);
            }),
            default => null,
        };
    }

    /**
     * @param Builder<Employee> $query
     */
    private function applyUpdatedSince(Builder $query, ?string $updatedSince): void
    {
        if ($updatedSince === null || trim($updatedSince) === '') {
            return;
        }
        $query->where('updated_at', '>=', CarbonImmutable::parse($updatedSince)->utc());
    }
}
