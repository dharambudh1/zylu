<?php

declare(strict_types=1);

namespace App\Services;

use App\Models\Employee;
use Carbon\CarbonImmutable;
use Illuminate\Support\Str;

final readonly class EmployeeService
{
    public function __construct(private EmployeeCacheService $cache) {}

    /**
     * @param array<string, mixed> $data
     * @return array{employee: Employee, created: bool}
     */
    public function create(array $data): array
    {
        $id = isset($data['id']) && is_string($data['id']) && $data['id'] !== ''
            ? $data['id']
            : Str::uuid()->toString();

        $existing = Employee::withTrashed()->find($id);
        if ($existing !== null) {
            return ['employee' => $existing, 'created' => false];
        }

        $payload = $this->normalizePayload($data);
        $payload['id'] = $id;
        $payload['version'] = 1;

        $employee = Employee::create($payload);
        $this->cache->invalidateAll();

        return ['employee' => $employee->fresh() ?? $employee, 'created' => true];
    }

    /**
     * @param array<string, mixed> $data
     * @return array{employee: Employee, conflict: bool}
     */
    public function update(Employee $employee, array $data): array
    {
        if (isset($data['client_updated_at']) && is_string($data['client_updated_at'])) {
            $incoming = CarbonImmutable::parse($data['client_updated_at'])->utc();
            $serverTs = ($employee->client_updated_at ?? $employee->updated_at)->utc();
            if ($incoming->lt($serverTs)) {
                return ['employee' => $employee, 'conflict' => true];
            }
        }

        $payload = $this->normalizePayload($data);
        $payload['version'] = $employee->version + 1;

        $employee->update($payload);
        $this->cache->invalidateAll();

        return ['employee' => $employee->fresh() ?? $employee, 'conflict' => false];
    }

    public function softDelete(Employee $employee): Employee
    {
        $employee->delete();
        $this->cache->invalidateAll();

        return $employee->fresh() ?? $employee;
    }

    public function restore(Employee $employee): Employee
    {
        $employee->restore();
        $this->cache->invalidateAll();

        return $employee->fresh() ?? $employee;
    }

    public function forceDelete(Employee $employee): void
    {
        $employee->forceDelete();
        $this->cache->invalidateAll();
    }

    /**
     * @param array<string, mixed> $data
     * @return array<string, mixed>
     */
    private function normalizePayload(array $data): array
    {
        if (isset($data['employee_code']) && is_string($data['employee_code'])) {
            $data['employee_code'] = strtoupper(trim($data['employee_code']));
        }
        if (isset($data['email']) && is_string($data['email'])) {
            $data['email'] = strtolower(trim($data['email']));
        }
        if (isset($data['first_name']) && is_string($data['first_name'])) {
            $data['first_name'] = trim($data['first_name']);
        }
        if (isset($data['last_name']) && is_string($data['last_name'])) {
            $data['last_name'] = trim($data['last_name']);
        }

        return $data;
    }
}
