<?php

declare(strict_types=1);

use App\DTOs\EmployeeFilterParams;
use App\Models\User;
use App\Providers\AppServiceProvider;
use App\Services\EmployeeQueryBuilder;
use App\Services\TenureCalculator;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

uses(TestCase::class, RefreshDatabase::class);

it('auto-generates UUID when id is omitted and handles unknown sort/tier fallbacks', function (): void {
    Sanctum::actingAs(User::factory()->create());

    $this->postJson('/api/v1/employees', [
        'employee_code' => 'ZYL-AUTO1',
        'first_name' => 'Auto',
        'last_name' => 'Uuid',
        'email' => 'auto@zylu.local',
        'designation' => 'Engineer',
        'department' => 'Engineering',
        'total_experience_months' => 24,
        'relevant_experience_months' => 24,
        'joining_date' => '2024-01-01',
        'employment_status' => 'active',
        'employment_type' => 'full_time',
    ])->assertCreated();

    $builder = new EmployeeQueryBuilder(new TenureCalculator);
    $sql = $builder->build(new EmployeeFilterParams(sortBy: 'not_allowed', tier: 'unknown_tier'))->toSql();

    expect($sql)->toContain('order by "updated_at" desc');
});

it('configures WAL pragmas on a file-backed sqlite connection', function (): void {
    $tempFile = tempnam(sys_get_temp_dir(), 'zylu_wal_');
    expect($tempFile)->not->toBeFalse();

    $originalDefault = config('database.default');
    config([
        'database.default' => 'sqlite_wal_test',
        'database.connections.sqlite_wal_test' => [
            'driver' => 'sqlite',
            'database' => $tempFile,
            'prefix' => '',
            'foreign_key_constraints' => true,
        ],
    ]);

    try {
        (new AppServiceProvider($this->app))->boot();
        $mode = DB::connection('sqlite_wal_test')->selectOne('PRAGMA journal_mode;');
        expect(strtolower((string) ($mode->journal_mode ?? '')))->toBe('wal');
    } finally {
        DB::disconnect('sqlite_wal_test');
        config(['database.default' => $originalDefault]);
        if (is_string($tempFile) && file_exists($tempFile)) {
            @unlink($tempFile);
            @unlink($tempFile.'-wal');
            @unlink($tempFile.'-shm');
        }
    }
});
