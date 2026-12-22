<?php

declare(strict_types=1);

namespace App\DTOs;

final readonly class EmployeeFilterParams
{
    /**
     * @param list<string> $statuses
     * @param list<string> $types
     * @param list<string> $workModes
     */
    public function __construct(
        public ?string $search = null,
        public array $statuses = [],
        public array $types = [],
        public array $workModes = [],
        public ?string $department = null,
        public ?bool $highlighted = null,
        public ?string $tier = null,
        public string $trashed = 'none',
        public string $sortBy = 'updated_at',
        public string $sortDir = 'desc',
        public int $perPage = 15,
        public ?string $updatedSince = null,
    ) {}
}
