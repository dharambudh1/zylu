<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Enums\EmploymentStatus;
use App\Enums\EmploymentType;
use App\Enums\WorkMode;
use App\Models\Employee;
use Carbon\CarbonImmutable;
use Illuminate\Database\Seeder;

class EmployeeSeeder extends Seeder
{
    public function run(): void
    {
        $today = CarbonImmutable::now('Asia/Kolkata')->startOfDay();

        $curated = [
            ['code' => 'ZYL-0001', 'first' => 'Aarav', 'last' => 'Sharma', 'email' => 'aarav.sharma@zylu.local', 'role' => 'Principal Architect', 'dept' => 'Engineering', 'loc' => 'Bengaluru', 'mode' => WorkMode::Hybrid, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(13)->subDays(20), 'total' => 192, 'rel' => 176],
            ['code' => 'ZYL-0002', 'first' => 'Priya', 'last' => 'Nair', 'email' => 'priya.nair@zylu.local', 'role' => 'VP of Engineering', 'dept' => 'Engineering', 'loc' => 'Kochi', 'mode' => WorkMode::Remote, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(9)->subMonths(4), 'total' => 156, 'rel' => 140],
            ['code' => 'ZYL-0003', 'first' => 'Rohan', 'last' => 'Kulkarni', 'email' => 'rohan.kulkarni@zylu.local', 'role' => 'Staff Flutter Lead', 'dept' => 'Engineering', 'loc' => 'Pune', 'mode' => WorkMode::Hybrid, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(6)->subMonths(2), 'total' => 104, 'rel' => 92],
            ['code' => 'ZYL-0004', 'first' => 'Ananya', 'last' => 'Reddy', 'email' => 'ananya.reddy@zylu.local', 'role' => 'Director of Product', 'dept' => 'Product', 'loc' => 'Hyderabad', 'mode' => WorkMode::Onsite, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(5)->subDays(1), 'total' => 96, 'rel' => 84],
            // Exact 5-year anniversary edge case: MUST NOT be highlighted green.
            ['code' => 'ZYL-0005', 'first' => 'Vikram', 'last' => 'Iyer', 'email' => 'vikram.iyer@zylu.local', 'role' => 'Senior Backend Engineer', 'dept' => 'Engineering', 'loc' => 'Chennai', 'mode' => WorkMode::Hybrid, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(5), 'total' => 88, 'rel' => 76],
            ['code' => 'ZYL-0006', 'first' => 'Meera', 'last' => 'Rao', 'email' => 'meera.rao@zylu.local', 'role' => 'Lead Designer', 'dept' => 'Design', 'loc' => 'Bengaluru', 'mode' => WorkMode::Remote, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(3)->subMonths(8), 'total' => 72, 'rel' => 60],
            ['code' => 'ZYL-0007', 'first' => 'Karthik', 'last' => 'Subramanian', 'email' => 'karthik.s@zylu.local', 'role' => 'Engineering Manager', 'dept' => 'Engineering', 'loc' => 'Chennai', 'mode' => WorkMode::Onsite, 'status' => EmploymentStatus::Inactive, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(7), 'total' => 112, 'rel' => 100],
            ['code' => 'ZYL-0008', 'first' => 'Sneha', 'last' => 'Patel', 'email' => 'sneha.patel@zylu.local', 'role' => 'HR Business Partner', 'dept' => 'People', 'loc' => 'Ahmedabad', 'mode' => WorkMode::Hybrid, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(2)->subMonths(1), 'total' => 48, 'rel' => 40],
            ['code' => 'ZYL-0009', 'first' => 'Siddharth', 'last' => 'Verma', 'email' => 'siddharth.v@zylu.local', 'role' => 'Data Analyst', 'dept' => 'Operations', 'loc' => 'Gurugram', 'mode' => WorkMode::Remote, 'status' => EmploymentStatus::ServingNoticePeriod, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(6), 'total' => 84, 'rel' => 72],
            ['code' => 'ZYL-0010', 'first' => 'Divya', 'last' => 'Krishnan', 'email' => 'divya.k@zylu.local', 'role' => 'UI/UX Intern', 'dept' => 'Design', 'loc' => 'Bengaluru', 'mode' => WorkMode::Onsite, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::Intern, 'join' => $today->subMonths(4), 'total' => 4, 'rel' => 4],
            // Leap-year joiner (2020-02-29) — strictly > 5 years.
            ['code' => 'ZYL-0011', 'first' => 'Nikhil', 'last' => 'Deshmukh', 'email' => 'nikhil.d@zylu.local', 'role' => 'Security Architect', 'dept' => 'Engineering', 'loc' => 'Mumbai', 'mode' => WorkMode::Remote, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::Consultant, 'join' => CarbonImmutable::create(2020, 2, 29, 0, 0, 0, 'Asia/Kolkata'), 'total' => 140, 'rel' => 132],
        ];

        foreach ($curated as $row) {
            Employee::withTrashed()->firstOrCreate(
                ['employee_code' => $row['code']],
                [
                    'first_name' => $row['first'],
                    'last_name' => $row['last'],
                    'email' => $row['email'],
                    'phone_number' => '+9198765432'.substr($row['code'], -2),
                    'designation' => $row['role'],
                    'department' => $row['dept'],
                    'total_experience_months' => $row['total'],
                    'relevant_experience_months' => $row['rel'],
                    'joining_date' => $row['join']->format('Y-m-d'),
                    'employment_status' => $row['status'],
                    'employment_type' => $row['type'],
                    'work_location' => $row['loc'],
                    'work_mode' => $row['mode'],
                    'notes' => 'Seeded sample record for evaluation.',
                    'client_updated_at' => CarbonImmutable::now('UTC'),
                ],
            );
        }

        if (Employee::withTrashed()->count() < 26) {
            Employee::factory()->count(4)->veteran()->create();
            Employee::factory()->count(2)->pillar()->create();
            Employee::factory()->count(6)->create();
            Employee::factory()->count(2)->relieved()->create();
            Employee::factory()->trashed()->create(['employee_code' => 'ZYL-TR01']);
        }
    }
}
