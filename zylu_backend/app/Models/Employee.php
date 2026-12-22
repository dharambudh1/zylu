<?php

declare(strict_types=1);

namespace App\Models;

use App\Enums\EmploymentStatus;
use App\Enums\EmploymentType;
use App\Enums\WorkMode;
use Carbon\CarbonImmutable;
use Database\Factories\EmployeeFactory;
use Illuminate\Database\Eloquent\Concerns\HasUuids;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * @property string $id
 * @property string $employee_code
 * @property string|null $photo_url
 * @property string $first_name
 * @property string $last_name
 * @property string $email
 * @property string|null $phone_number
 * @property string $designation
 * @property string $department
 * @property int $total_experience_months
 * @property int $relevant_experience_months
 * @property CarbonImmutable $joining_date
 * @property CarbonImmutable|null $resignation_date
 * @property CarbonImmutable|null $relieving_date
 * @property EmploymentStatus $employment_status
 * @property EmploymentType $employment_type
 * @property string|null $work_location
 * @property WorkMode|null $work_mode
 * @property string|null $notes
 * @property CarbonImmutable|null $client_updated_at
 * @property int $version
 * @property CarbonImmutable $created_at
 * @property CarbonImmutable $updated_at
 * @property CarbonImmutable|null $deleted_at
 */
class Employee extends Model
{
    /** @use HasFactory<EmployeeFactory> */
    use HasFactory, HasUuids, SoftDeletes;

    public $incrementing = false;

    protected $keyType = 'string';

    /**
     * @var list<string>
     */
    protected $fillable = [
        'id',
        'employee_code',
        'photo_url',
        'first_name',
        'last_name',
        'email',
        'phone_number',
        'designation',
        'department',
        'total_experience_months',
        'relevant_experience_months',
        'joining_date',
        'resignation_date',
        'relieving_date',
        'employment_status',
        'employment_type',
        'work_location',
        'work_mode',
        'notes',
        'client_updated_at',
        'version',
    ];

    /**
     * @return array<string, string>
     */
    protected function casts(): array
    {
        return [
            'total_experience_months' => 'integer',
            'relevant_experience_months' => 'integer',
            'joining_date' => 'immutable_date',
            'resignation_date' => 'immutable_date',
            'relieving_date' => 'immutable_date',
            'employment_status' => EmploymentStatus::class,
            'employment_type' => EmploymentType::class,
            'work_mode' => WorkMode::class,
            'client_updated_at' => 'immutable_datetime',
            'version' => 'integer',
            'created_at' => 'immutable_datetime',
            'updated_at' => 'immutable_datetime',
            'deleted_at' => 'immutable_datetime',
        ];
    }

    public function getFullNameAttribute(): string
    {
        return trim($this->first_name.' '.$this->last_name);
    }
}
