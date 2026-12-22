<?php

declare(strict_types=1);

use App\Models\Employee;
use App\Models\User;
use Laravel\Sanctum\Sanctum;

beforeEach(function (): void {
    Sanctum::actingAs(User::factory()->create());
});

it('computes KPI stats and distinct sorted departments', function (): void {
    Employee::factory()->legend()->create(['department' => 'Engineering']);
    Employee::factory()->pillar()->create(['department' => 'Design']);
    Employee::factory()->veteran()->create(['department' => 'Engineering']);
    Employee::factory()->exactFiveYears()->create(['department' => 'Product']);
    Employee::factory()->relieved()->create(['department' => 'Operations']);
    $deleted = Employee::factory()->create(['department' => 'Finance']);
    $deleted->delete();

    $this->getJson('/api/v1/employees/stats')
        ->assertOk()
        ->assertJsonPath('data.total', 5)
        ->assertJsonPath('data.active', 4)
        ->assertJsonPath('data.highlighted', 3)
        ->assertJsonPath('data.trashed', 1)
        ->assertJsonPath('data.tiers.veteran', 1)
        ->assertJsonPath('data.tiers.pillar', 1)
        ->assertJsonPath('data.tiers.legend', 1)
        ->assertJsonPath('data.departments', ['Design', 'Engineering', 'Operations', 'Product']);
});
