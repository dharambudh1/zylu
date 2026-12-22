<?php

declare(strict_types=1);

namespace App\Http\Requests;

use App\Enums\EmploymentStatus;
use App\Enums\EmploymentType;
use App\Enums\WorkMode;
use App\Http\Requests\Concerns\NormalizesEmployeeInput;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class UpdateEmployeeRequest extends FormRequest
{
    use NormalizesEmployeeInput;

    public function authorize(): bool
    {
        return true;
    }

    /**
     * @return array<string, list<mixed>>
     */
    public function rules(): array
    {
        $routeId = $this->route('employee');
        $employeeId = is_string($routeId) ? $routeId : '';
        $hasResignation = is_string($this->input('resignation_date')) && $this->input('resignation_date') !== '';
        $relievingMinRule = $hasResignation ? 'after_or_equal:resignation_date' : 'after_or_equal:joining_date';

        return [
            'employee_code' => [
                'required',
                'string',
                'min:3',
                'max:32',
                'regex:/^[A-Z0-9][A-Z0-9\-_]*$/',
                Rule::unique('employees', 'employee_code')->ignore($employeeId),
            ],
            'photo_url' => ['nullable', 'url:http,https', 'max:2048'],
            'first_name' => ['required', 'string', 'min:1', 'max:80'],
            'last_name' => ['required', 'string', 'min:1', 'max:80'],
            'email' => [
                'required',
                'string',
                'email',
                'max:255',
                Rule::unique('employees', 'email')->ignore($employeeId),
            ],
            'phone_number' => ['nullable', 'string', 'max:24', 'regex:/^\+?[0-9\s\-()]{7,20}$/'],
            'designation' => ['required', 'string', 'min:2', 'max:120'],
            'department' => ['required', 'string', 'min:2', 'max:100'],
            'total_experience_months' => ['required', 'integer', 'min:0', 'max:1200'],
            'relevant_experience_months' => ['required', 'integer', 'min:0', 'lte:total_experience_months'],
            'joining_date' => ['required', 'date_format:Y-m-d'],
            'resignation_date' => ['nullable', 'date_format:Y-m-d', 'after_or_equal:joining_date'],
            'relieving_date' => ['nullable', 'date_format:Y-m-d', $relievingMinRule],
            'employment_status' => ['required', 'string', Rule::in(EmploymentStatus::values())],
            'employment_type' => ['required', 'string', Rule::in(EmploymentType::values())],
            'work_location' => ['nullable', 'string', 'min:2', 'max:120'],
            'work_mode' => ['nullable', 'string', Rule::in(WorkMode::values())],
            'notes' => ['nullable', 'string', 'max:1000'],
            'client_updated_at' => ['nullable', 'date'],
        ];
    }
}
