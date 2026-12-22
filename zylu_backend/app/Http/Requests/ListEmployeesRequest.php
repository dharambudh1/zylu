<?php

declare(strict_types=1);

namespace App\Http\Requests;

use App\DTOs\EmployeeFilterParams;
use App\Enums\EmploymentStatus;
use App\Enums\EmploymentType;
use App\Enums\TenureTier;
use App\Enums\WorkMode;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class ListEmployeesRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, list<mixed>>
     */
    public function rules(): array
    {
        return [
            'search' => ['nullable', 'string', 'max:120'],
            'status' => ['nullable', 'string'],
            'type' => ['nullable', 'string'],
            'work_mode' => ['nullable', 'string'],
            'department' => ['nullable', 'string', 'max:100'],
            'highlighted' => ['nullable', 'string', Rule::in(['true', 'false', '1', '0'])],
            'tier' => ['nullable', 'string', Rule::in(TenureTier::values())],
            'trashed' => ['nullable', 'string', Rule::in(['none', 'only', 'with'])],
            'sort_by' => [
                'nullable',
                'string',
                Rule::in([
                    'joining_date',
                    'first_name',
                    'last_name',
                    'employee_code',
                    'department',
                    'total_experience_months',
                    'updated_at',
                    'created_at',
                ]),
            ],
            'sort_dir' => ['nullable', 'string', Rule::in(['asc', 'desc'])],
            'per_page' => ['nullable', 'integer', 'min:1', 'max:100'],
            'page' => ['nullable', 'integer', 'min:1'],
            'updated_since' => ['nullable', 'date'],
        ];
    }

    public function toFilterParams(): EmployeeFilterParams
    {
        $maxPerPageRaw = config('zylu.max_per_page', 100);
        $defaultPerPageRaw = config('zylu.default_per_page', 15);
        $maxPerPage = is_int($maxPerPageRaw) ? $maxPerPageRaw : 100;
        $defaultPerPage = is_int($defaultPerPageRaw) ? $defaultPerPageRaw : 15;

        $perPageRaw = $this->integer('per_page', $defaultPerPage);
        $perPage = max(1, min($maxPerPage, $perPageRaw));

        $highlightedRaw = $this->query('highlighted');
        $highlighted = match (is_string($highlightedRaw) ? $highlightedRaw : null) {
            'true', '1' => true,
            'false', '0' => false,
            default => null,
        };

        $search = $this->query('search');
        $department = $this->query('department');
        $tier = $this->query('tier');
        $trashed = $this->query('trashed');
        $sortBy = $this->query('sort_by');
        $sortDir = $this->query('sort_dir');
        $updatedSince = $this->query('updated_since');

        return new EmployeeFilterParams(
            search: is_string($search) ? $search : null,
            statuses: $this->parseAllowedCsv($this->query('status'), EmploymentStatus::values()),
            types: $this->parseAllowedCsv($this->query('type'), EmploymentType::values()),
            workModes: $this->parseAllowedCsv($this->query('work_mode'), WorkMode::values()),
            department: is_string($department) ? $department : null,
            highlighted: $highlighted,
            tier: is_string($tier) ? $tier : null,
            trashed: is_string($trashed) ? $trashed : 'none',
            sortBy: is_string($sortBy) ? $sortBy : 'updated_at',
            sortDir: is_string($sortDir) ? $sortDir : 'desc',
            perPage: $perPage,
            updatedSince: is_string($updatedSince) ? $updatedSince : null,
        );
    }

    /**
     * @param list<string> $allowed
     * @return list<string>
     */
    private function parseAllowedCsv(mixed $raw, array $allowed): array
    {
        if (! is_string($raw) || trim($raw) === '') {
            return [];
        }
        $parts = array_map('trim', explode(',', $raw));

        return array_values(array_filter(
            $parts,
            static fn (string $value): bool => in_array($value, $allowed, true),
        ));
    }
}
