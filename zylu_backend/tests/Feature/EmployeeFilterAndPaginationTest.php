<?php

declare(strict_types=1);

use App\Enums\EmploymentStatus;
use App\Enums\EmploymentType;
use App\Enums\WorkMode;
use App\Models\Employee;
use App\Models\User;
use Carbon\CarbonImmutable;
use Laravel\Sanctum\Sanctum;

beforeEach(function (): void {
    Sanctum::actingAs(User::factory()->create());
});

it('filters by search, facets, highlighted boundary, tiers, trashed, sort, and updated_since', function (): void {
    $today = CarbonImmutable::now('Asia/Kolkata')->startOfDay();

    Employee::factory()->legend()->create([
        'first_name' => 'Aarav',
        'last_name' => 'Legend',
        'department' => 'Engineering',
        'work_mode' => WorkMode::Remote,
        'employment_type' => EmploymentType::FullTime,
    ]);
    Employee::factory()->pillar()->create([
        'department' => 'Engineering',
        'work_mode' => WorkMode::Onsite,
    ]);
    Employee::factory()->veteran()->create(['department' => 'Product']);
    Employee::factory()->exactFiveYears()->create(['first_name' => 'ExactFive', 'department' => 'Design']);
    Employee::factory()->create([
        'employment_status' => EmploymentStatus::Active,
        'department' => 'Finance',
        'joining_date' => $today->subYearsNoOverflow(2)->format('Y-m-d'),
    ]);
    Employee::factory()->create([
        'employment_status' => EmploymentStatus::Active,
        'department' => 'Operations',
        'joining_date' => $today->subMonths(3)->format('Y-m-d'),
    ]);
    $trashed = Employee::factory()->create();
    $trashed->delete();

    $this->getJson('/api/v1/employees?search=aarav')->assertOk()->assertJsonPath('meta.total', 1);
    $this->getJson('/api/v1/employees?status=active&type=full_time&work_mode=remote&department=Engineering')->assertOk()->assertJsonPath('meta.total', 1);
    $this->getJson('/api/v1/employees?highlighted=true')->assertOk()->assertJsonPath('meta.total', 3);
    $this->getJson('/api/v1/employees?highlighted=false')->assertOk()->assertJsonPath('meta.total', 3);
    $this->getJson('/api/v1/employees?tier=legend')->assertOk()->assertJsonPath('meta.total', 1);
    $this->getJson('/api/v1/employees?tier=pillar')->assertOk()->assertJsonPath('meta.total', 1);
    $this->getJson('/api/v1/employees?tier=veteran')->assertOk()->assertJsonPath('meta.total', 1);
    $this->getJson('/api/v1/employees?tier=established')->assertOk()->assertJsonPath('meta.total', 1);
    $this->getJson('/api/v1/employees?tier=rising')->assertOk()->assertJsonPath('meta.total', 1);
    $this->getJson('/api/v1/employees?tier=none')->assertOk()->assertJsonPath('meta.total', 1);
    $this->getJson('/api/v1/employees?trashed=only')->assertOk()->assertJsonPath('meta.total', 1);
    $this->getJson('/api/v1/employees?trashed=with')->assertOk()->assertJsonPath('meta.total', 7);
    $this->getJson('/api/v1/employees?sort_by=first_name&sort_dir=asc&per_page=2')->assertOk()->assertJsonCount(2, 'data');
    $this->getJson('/api/v1/employees?updated_since='.urlencode(CarbonImmutable::now('UTC')->subHour()->toISOString()))
        ->assertOk()->assertJsonPath('meta.total', 6);
});
