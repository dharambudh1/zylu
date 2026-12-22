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
            ['code' => 'ZYL-0012', 'first' => 'Kavya', 'last' => 'Menon', 'email' => 'kavya.m@zylu.local', 'role' => 'Senior QA Engineer', 'dept' => 'Engineering', 'loc' => 'Kochi', 'mode' => WorkMode::Hybrid, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(6)->subMonths(5), 'total' => 98, 'rel' => 86],
            ['code' => 'ZYL-0013', 'first' => 'Arjun', 'last' => 'Mehta', 'email' => 'arjun.m@zylu.local', 'role' => 'Cloud Engineer', 'dept' => 'Engineering', 'loc' => 'Pune', 'mode' => WorkMode::Remote, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(5)->subMonths(9), 'total' => 90, 'rel' => 80],
            ['code' => 'ZYL-0014', 'first' => 'Neha', 'last' => 'Gupta', 'email' => 'neha.g@zylu.local', 'role' => 'Finance Lead', 'dept' => 'Finance', 'loc' => 'Delhi', 'mode' => WorkMode::Onsite, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(7)->subMonths(3), 'total' => 120, 'rel' => 108],
            ['code' => 'ZYL-0015', 'first' => 'Rahul', 'last' => 'Joshi', 'email' => 'rahul.j@zylu.local', 'role' => 'DevOps Lead', 'dept' => 'Engineering', 'loc' => 'Bengaluru', 'mode' => WorkMode::Hybrid, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(6)->subMonths(8), 'total' => 110, 'rel' => 98],
            ['code' => 'ZYL-0016', 'first' => 'Shruti', 'last' => 'Bansal', 'email' => 'shruti.b@zylu.local', 'role' => 'Head of Design', 'dept' => 'Design', 'loc' => 'Mumbai', 'mode' => WorkMode::Hybrid, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(8)->subMonths(7), 'total' => 148, 'rel' => 136],
            ['code' => 'ZYL-0017', 'first' => 'Aditya', 'last' => 'Shetty', 'email' => 'aditya.s@zylu.local', 'role' => 'Operations Manager', 'dept' => 'Operations', 'loc' => 'Hyderabad', 'mode' => WorkMode::Onsite, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(9)->subMonths(1), 'total' => 152, 'rel' => 138],
            ['code' => 'ZYL-0018', 'first' => 'Ishita', 'last' => 'Sen', 'email' => 'ishita.s@zylu.local', 'role' => 'Product Manager', 'dept' => 'Product', 'loc' => 'Kolkata', 'mode' => WorkMode::Remote, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(3)->subMonths(2), 'total' => 64, 'rel' => 56],
            ['code' => 'ZYL-0019', 'first' => 'Varun', 'last' => 'Kapoor', 'email' => 'varun.k@zylu.local', 'role' => 'Mobile Engineer', 'dept' => 'Engineering', 'loc' => 'Gurugram', 'mode' => WorkMode::Hybrid, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(1)->subMonths(10), 'total' => 42, 'rel' => 36],
            ['code' => 'ZYL-0020', 'first' => 'Tanvi', 'last' => 'Desai', 'email' => 'tanvi.d@zylu.local', 'role' => 'Talent Specialist', 'dept' => 'People', 'loc' => 'Ahmedabad', 'mode' => WorkMode::Onsite, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(2)->subMonths(5), 'total' => 50, 'rel' => 42],
            ['code' => 'ZYL-0021', 'first' => 'Karan', 'last' => 'Malhotra', 'email' => 'karan.m@zylu.local', 'role' => 'Backend Engineer', 'dept' => 'Engineering', 'loc' => 'Noida', 'mode' => WorkMode::Remote, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::Contractual, 'join' => $today->subYearsNoOverflow(1)->subMonths(3), 'total' => 36, 'rel' => 30],
            ['code' => 'ZYL-0022', 'first' => 'Pooja', 'last' => 'Hegde', 'email' => 'pooja.h@zylu.local', 'role' => 'QA Analyst', 'dept' => 'Engineering', 'loc' => 'Bengaluru', 'mode' => WorkMode::Hybrid, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subMonths(9), 'total' => 28, 'rel' => 22],
            ['code' => 'ZYL-0023', 'first' => 'Deepak', 'last' => 'Yadav', 'email' => 'deepak.y@zylu.local', 'role' => 'Support Lead', 'dept' => 'Operations', 'loc' => 'Jaipur', 'mode' => WorkMode::Remote, 'status' => EmploymentStatus::Active, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(4)->subMonths(1), 'total' => 76, 'rel' => 68],
            ['code' => 'ZYL-0024', 'first' => 'Nandini', 'last' => 'Pillai', 'email' => 'nandini.p@zylu.local', 'role' => 'Design Lead', 'dept' => 'Design', 'loc' => 'Kochi', 'mode' => WorkMode::Remote, 'status' => EmploymentStatus::Relieved, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(6), 'relieving' => $today->subMonths(3), 'total' => 92, 'rel' => 84],
            ['code' => 'ZYL-0025', 'first' => 'Ritesh', 'last' => 'Agarwal', 'email' => 'ritesh.a@zylu.local', 'role' => 'Systems Analyst', 'dept' => 'Finance', 'loc' => 'Mumbai', 'mode' => WorkMode::Onsite, 'status' => EmploymentStatus::Relieved, 'type' => EmploymentType::FullTime, 'join' => $today->subYearsNoOverflow(6)->subMonths(4), 'relieving' => $today->subMonths(6), 'total' => 96, 'rel' => 88],
            ['code' => 'ZYL-TR01', 'first' => 'Sameer', 'last' => 'Bhat', 'email' => 'sameer.b@zylu.local', 'role' => 'Former Contractor', 'dept' => 'Operations', 'loc' => 'Pune', 'mode' => WorkMode::Remote, 'status' => EmploymentStatus::Terminated, 'type' => EmploymentType::Contractual, 'join' => $today->subYearsNoOverflow(3), 'relieving' => $today->subYear(), 'total' => 60, 'rel' => 48, 'trashed' => true],
        ];

        foreach ($curated as $row) {
            $employee = Employee::withTrashed()->firstOrCreate(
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
                    'relieving_date' => isset($row['relieving']) ? $row['relieving']->format('Y-m-d') : null,
                    'employment_status' => $row['status'],
                    'employment_type' => $row['type'],
                    'work_location' => $row['loc'],
                    'work_mode' => $row['mode'],
                    'notes' => 'Seeded sample record for evaluation.',
                    'client_updated_at' => CarbonImmutable::now('UTC'),
                ],
            );

            if (($row['trashed'] ?? false) && ! $employee->trashed()) {
                $employee->delete();
            }
        }
    }
}
