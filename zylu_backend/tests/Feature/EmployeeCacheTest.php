<?php

declare(strict_types=1);

use App\Models\Employee;
use App\Models\User;
use App\Services\EmployeeCacheService;
use Laravel\Sanctum\Sanctum;

beforeEach(function (): void {
    Sanctum::actingAs(User::factory()->create());
});

it('caches stats with version-keyed TTL and invalidates on writes', function (): void {
    $cache = app(EmployeeCacheService::class);
    $v1 = $cache->currentVersion();

    Employee::factory()->veteran()->create(['department' => 'Engineering']);

    $this->getJson('/api/v1/employees/stats')
        ->assertOk()
        ->assertJsonPath('data.total', 1);

    $this->postJson('/api/v1/employees', [
        'employee_code' => '  zyl-cache1  ',
        'first_name' => '  Neha  ',
        'last_name' => '  Gupta  ',
        'email' => '  NEHA.GUPTA@zylu.local  ',
        'phone_number' => '   ',
        'designation' => '  QA Lead  ',
        'department' => '  Quality  ',
        'total_experience_months' => 48,
        'relevant_experience_months' => 48,
        'joining_date' => '2024-01-15',
        'employment_status' => 'active',
        'employment_type' => 'full_time',
    ])->assertCreated()
        ->assertJsonPath('data.employee_code', 'ZYL-CACHE1')
        ->assertJsonPath('data.first_name', 'Neha')
        ->assertJsonPath('data.last_name', 'Gupta')
        ->assertJsonPath('data.email', 'neha.gupta@zylu.local')
        ->assertJsonPath('data.phone_number', null);

    expect($cache->currentVersion())->toBeGreaterThan($v1);

    $this->getJson('/api/v1/employees/stats')
        ->assertOk()
        ->assertJsonPath('data.total', 2);
});
