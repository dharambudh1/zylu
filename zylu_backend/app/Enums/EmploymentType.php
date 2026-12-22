<?php

declare(strict_types=1);

namespace App\Enums;

enum EmploymentType: string
{
    case FullTime = 'full_time';
    case PartTime = 'part_time';
    case Contractual = 'contractual';
    case Intern = 'intern';
    case Consultant = 'consultant';
    case Freelancer = 'freelancer';

    /**
     * @return list<string>
     */
    public static function values(): array
    {
        return array_map(static fn (self $case): string => $case->value, self::cases());
    }
}
