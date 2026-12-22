<?php

declare(strict_types=1);

use App\Models\User;
use Carbon\CarbonImmutable;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;

beforeEach(function (): void {
    Sanctum::actingAs(User::factory()->create());
});

/**
 * @return array<string, mixed>
 */
function validEmployeePayload(array $overrides = []): array
{
    return array_merge([
        'id' => Str::uuid()->toString(),
        'employee_code' => 'zyl-1001',
        'first_name' => '  Asha  ',
        'last_name' => '  Menon  ',
        'email' => 'ASHA.MENON@zylu.local',
        'phone_number' => '+919876543210',
        'designation' => 'Senior Engineer',
        'department' => 'Engineering',
        'total_experience_months' => 96,
        'relevant_experience_months' => 84,
        'joining_date' => CarbonImmutable::now('Asia/Kolkata')->subYearsNoOverflow(6)->format('Y-m-d'),
        'employment_status' => 'active',
        'employment_type' => 'full_time',
        'work_location' => 'Bengaluru',
        'work_mode' => 'hybrid',
        'notes' => 'Offline test employee',
        'client_updated_at' => CarbonImmutable::now('UTC')->toISOString(),
    ], $overrides);
}

it('supports full CRUD, idempotent create, conflict check, soft delete, restore, and force delete', function (): void {
    $payload = validEmployeePayload();
    $id = $payload['id'];

    // Create -> 201 and normalized casing/trimming
    $this->postJson('/api/v1/employees', $payload)
        ->assertCreated()
        ->assertJsonPath('data.id', $id)
        ->assertJsonPath('data.employee_code', 'ZYL-1001')
        ->assertJsonPath('data.email', 'asha.menon@zylu.local')
        ->assertJsonPath('data.full_name', 'Asha Menon')
        ->assertJsonPath('data.is_highlighted', true)
        ->assertJsonPath('data.tenure_tier', 'veteran')
        ->assertJsonPath('data.version', 1);

    // Idempotent duplicate UUID -> 200
    $this->postJson('/api/v1/employees', $payload)
        ->assertOk()
        ->assertJsonPath('data.id', $id);

    // Show
    $this->getJson("/api/v1/employees/{$id}")
        ->assertOk()
        ->assertJsonPath('data.id', $id);

    // Stale client_updated_at -> 409 Conflict
    $stale = array_merge($payload, [
        'designation' => 'Outdated',
        'client_updated_at' => CarbonImmutable::now('UTC')->subHour()->toISOString(),
    ]);
    $this->putJson("/api/v1/employees/{$id}", $stale)
        ->assertStatus(409);

    // Valid update -> increments version
    $updated = array_merge($payload, [
        'designation' => 'Staff Engineer',
        'client_updated_at' => CarbonImmutable::now('UTC')->addMinute()->toISOString(),
    ]);
    $this->putJson("/api/v1/employees/{$id}", $updated)
        ->assertOk()
        ->assertJsonPath('data.designation', 'Staff Engineer')
        ->assertJsonPath('data.version', 2);

    // Soft delete
    $this->deleteJson("/api/v1/employees/{$id}")
        ->assertOk()
        ->assertJsonPath('data.id', $id);

    // Hidden from normal show, visible with_trashed=1
    $this->getJson("/api/v1/employees/{$id}")->assertNotFound();
    $this->getJson("/api/v1/employees/{$id}?with_trashed=1")->assertOk();

    // Restore
    $this->postJson("/api/v1/employees/{$id}/restore")
        ->assertOk()
        ->assertJsonPath('data.deleted_at', null);

    // Force delete
    $this->deleteJson("/api/v1/employees/{$id}/force")->assertNoContent();
    $this->getJson("/api/v1/employees/{$id}?with_trashed=1")->assertNotFound();
});

it('returns 404 for missing employee across show, update, delete, restore, and force delete', function (): void {
    $missing = Str::uuid()->toString();
    $payload = validEmployeePayload(['id' => $missing, 'employee_code' => 'ZYL-9999', 'email' => 'missing@zylu.local']);

    $this->getJson("/api/v1/employees/{$missing}")->assertNotFound();
    $this->putJson("/api/v1/employees/{$missing}", $payload)->assertNotFound();
    $this->deleteJson("/api/v1/employees/{$missing}")->assertNotFound();
    $this->postJson("/api/v1/employees/{$missing}/restore")->assertNotFound();
    $this->deleteJson("/api/v1/employees/{$missing}/force")->assertNotFound();
});
