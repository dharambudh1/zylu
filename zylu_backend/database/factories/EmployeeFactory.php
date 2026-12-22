<?php

declare(strict_types=1);

namespace Database\Factories;

use App\Enums\EmploymentStatus;
use App\Enums\EmploymentType;
use App\Enums\WorkMode;
use App\Models\Employee;
use Carbon\CarbonImmutable;
use Illuminate\Database\Eloquent\Factories\Factory;
use Illuminate\Support\Str;

/**
 * @extends Factory<Employee>
 */
class EmployeeFactory extends Factory
{
    protected $model = Employee::class;

    /**
     * @return array<string, mixed>
     */
    public function definition(): array
    {
        $totalExp = $this->faker->numberBetween(12, 180);
        $relevantExp = $this->faker->numberBetween(6, $totalExp);

        return [
            'id' => Str::uuid()->toString(),
            'employee_code' => strtoupper($this->faker->unique()->bothify('ZYL-####')),
            'photo_url' => null,
            'first_name' => $this->faker->firstName(),
            'last_name' => $this->faker->lastName(),
            'email' => strtolower($this->faker->unique()->safeEmail()),
            'phone_number' => '+91'.$this->faker->numerify('9#########'),
            'designation' => $this->faker->randomElement([
                'Software Engineer',
                'Senior Flutter Engineer',
                'Backend Architect',
                'Product Manager',
                'QA Lead',
                'Design Lead',
            ]),
            'department' => $this->faker->randomElement([
                'Engineering',
                'Product',
                'Design',
                'Operations',
                'People',
                'Finance',
            ]),
            'total_experience_months' => $totalExp,
            'relevant_experience_months' => $relevantExp,
            'joining_date' => CarbonImmutable::now('Asia/Kolkata')->subYearsNoOverflow(2)->format('Y-m-d'),
            'resignation_date' => null,
            'relieving_date' => null,
            'employment_status' => EmploymentStatus::Active,
            'employment_type' => EmploymentType::FullTime,
            'work_location' => $this->faker->randomElement(['Bengaluru', 'Hyderabad', 'Mumbai', 'Pune', 'Chennai']),
            'work_mode' => $this->faker->randomElement(WorkMode::cases()),
            'notes' => null,
            'client_updated_at' => CarbonImmutable::now('UTC'),
            'version' => 1,
        ];
    }

    public function veteran(): static
    {
        return $this->state([
            'employment_status' => EmploymentStatus::Active,
            'joining_date' => CarbonImmutable::now('Asia/Kolkata')->subYearsNoOverflow(6)->subMonths(3)->format('Y-m-d'),
        ]);
    }

    public function pillar(): static
    {
        return $this->state([
            'employment_status' => EmploymentStatus::Active,
            'joining_date' => CarbonImmutable::now('Asia/Kolkata')->subYearsNoOverflow(9)->subMonths(6)->format('Y-m-d'),
        ]);
    }

    public function legend(): static
    {
        return $this->state([
            'employment_status' => EmploymentStatus::Active,
            'joining_date' => CarbonImmutable::now('Asia/Kolkata')->subYearsNoOverflow(13)->subMonths(2)->format('Y-m-d'),
        ]);
    }

    public function exactFiveYears(): static
    {
        return $this->state([
            'employment_status' => EmploymentStatus::Active,
            'joining_date' => CarbonImmutable::now('Asia/Kolkata')->subYearsNoOverflow(5)->format('Y-m-d'),
        ]);
    }

    public function relieved(): static
    {
        $join = CarbonImmutable::now('Asia/Kolkata')->subYearsNoOverflow(7);

        return $this->state([
            'employment_status' => EmploymentStatus::Relieved,
            'joining_date' => $join->format('Y-m-d'),
            'resignation_date' => $join->addYearsNoOverflow(6)->subMonth()->format('Y-m-d'),
            'relieving_date' => $join->addYearsNoOverflow(6)->format('Y-m-d'),
        ]);
    }
}
