<?php

declare(strict_types=1);

use App\Models\Employee;
use App\Models\User;
use Laravel\Sanctum\Sanctum;

beforeEach(function (): void {
    Sanctum::actingAs(User::factory()->create());
});

it('rejects invalid payloads and cross-field date/experience violations', function (): void {
    Employee::factory()->create([
        'employee_code' => 'ZYL-DUP1',
        'email' => 'dup@zylu.local',
    ]);

    $this->postJson('/api/v1/employees', [
        'employee_code' => 'zyl-dup1',
        'first_name' => '',
        'last_name' => '',
        'email' => 'DUP@zylu.local',
        'photo_url' => 'ftp://not-http.example/a.png',
        'phone_number' => 'abc',
        'designation' => 'Dev',
        'department' => 'Eng',
        'total_experience_months' => 10,
        'relevant_experience_months' => 20,
        'joining_date' => '2025-05-01',
        'resignation_date' => '2025-04-01',
        'relieving_date' => '2025-03-01',
        'employment_status' => 'invalid_status',
        'employment_type' => 'invalid_type',
        'work_mode' => 'invalid_mode',
    ])->assertUnprocessable()
        ->assertJsonValidationErrors([
            'employee_code',
            'first_name',
            'last_name',
            'email',
            'photo_url',
            'phone_number',
            'relevant_experience_months',
            'resignation_date',
            'relieving_date',
            'employment_status',
            'employment_type',
            'work_mode',
        ]);
});

it('rejects invalid sort_by and allows updating own unique code/email', function (): void {
    $emp = Employee::factory()->create([
        'employee_code' => 'ZYL-OWN1',
        'email' => 'own@zylu.local',
    ]);

    $this->getJson('/api/v1/employees?sort_by=drop_table')->assertUnprocessable();

    $this->putJson("/api/v1/employees/{$emp->id}", [
        'employee_code' => 'ZYL-OWN1',
        'first_name' => 'Updated',
        'last_name' => 'Name',
        'email' => 'own@zylu.local',
        'designation' => 'Lead',
        'department' => 'Engineering',
        'total_experience_months' => 24,
        'relevant_experience_months' => 18,
        'joining_date' => '2024-01-01',
        'employment_status' => 'active',
        'employment_type' => 'full_time',
    ])->assertOk();
});
