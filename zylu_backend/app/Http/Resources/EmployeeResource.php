<?php

declare(strict_types=1);

namespace App\Http\Resources;

use App\Models\Employee;
use App\Services\TenureCalculator;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

/**
 * @mixin Employee
 */
class EmployeeResource extends JsonResource
{
    /**
     * @return array<string, mixed>
     */
    public function toArray(Request $request): array
    {
        $calculator = app(TenureCalculator::class);
        $tenure = $calculator->calculate(
            joiningDate: $this->joining_date,
            status: $this->employment_status,
            relievingDate: $this->relieving_date,
        );

        return [
            'id' => $this->id,
            'employee_code' => $this->employee_code,
            'photo_url' => $this->photo_url,
            'first_name' => $this->first_name,
            'last_name' => $this->last_name,
            'full_name' => $this->full_name,
            'email' => $this->email,
            'phone_number' => $this->phone_number,
            'designation' => $this->designation,
            'department' => $this->department,
            'total_experience_months' => $this->total_experience_months,
            'relevant_experience_months' => $this->relevant_experience_months,
            'experience_in_current_company_months' => $tenure->experienceMonths,
            'tenure_breakdown' => $tenure->toBreakdownArray(),
            'is_highlighted' => $tenure->isHighlighted,
            'tenure_tier' => $tenure->tier->value,
            'joining_date' => $this->joining_date->format('Y-m-d'),
            'resignation_date' => $this->resignation_date?->format('Y-m-d'),
            'relieving_date' => $this->relieving_date?->format('Y-m-d'),
            'employment_status' => $this->employment_status->value,
            'employment_type' => $this->employment_type->value,
            'work_location' => $this->work_location,
            'work_mode' => $this->work_mode?->value,
            'notes' => $this->notes,
            'client_updated_at' => $this->client_updated_at?->utc()->toISOString(),
            'version' => $this->version,
            'created_at' => $this->created_at->utc()->toISOString(),
            'updated_at' => $this->updated_at->utc()->toISOString(),
            'deleted_at' => $this->deleted_at?->utc()->toISOString(),
        ];
    }
}
