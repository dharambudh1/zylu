<?php

declare(strict_types=1);

namespace App\Http\Requests\Concerns;

trait NormalizesEmployeeInput
{
    protected function prepareForValidation(): void
    {
        $trimFields = [
            'id',
            'employee_code',
            'photo_url',
            'first_name',
            'last_name',
            'email',
            'phone_number',
            'designation',
            'department',
            'work_location',
            'notes',
            'joining_date',
            'resignation_date',
            'relieving_date',
            'employment_status',
            'employment_type',
            'work_mode',
            'client_updated_at',
        ];

        $merged = [];
        foreach ($trimFields as $field) {
            $value = $this->input($field);
            if (! is_string($value)) {
                continue;
            }
            $trimmed = trim($value);
            if ($field === 'employee_code') {
                $merged[$field] = strtoupper($trimmed);
            } elseif ($field === 'email') {
                $merged[$field] = strtolower($trimmed);
            } elseif (in_array($field, ['photo_url', 'phone_number', 'work_location', 'notes', 'resignation_date', 'relieving_date', 'work_mode', 'client_updated_at'], true)) {
                $merged[$field] = $trimmed === '' ? null : $trimmed;
            } else {
                $merged[$field] = $trimmed;
            }
        }

        if ($merged !== []) {
            $this->merge($merged);
        }
    }
}
