<?php

declare(strict_types=1);

use App\Enums\EmploymentStatus;
use App\Enums\EmploymentType;
use App\Enums\TenureTier;
use App\Enums\WorkMode;

it('exposes enum values and ended status helper', function (): void {
    expect(EmploymentStatus::values())->toContain('active', 'relieved', 'retired')
        ->and(EmploymentStatus::Active->isEnded())->toBeFalse()
        ->and(EmploymentStatus::Inactive->isEnded())->toBeFalse()
        ->and(EmploymentStatus::ServingNoticePeriod->isEnded())->toBeFalse()
        ->and(EmploymentStatus::Relieved->isEnded())->toBeTrue()
        ->and(EmploymentStatus::Terminated->isEnded())->toBeTrue()
        ->and(EmploymentStatus::Retired->isEnded())->toBeTrue()
        ->and(EmploymentType::values())->toContain('full_time', 'intern', 'freelancer')
        ->and(WorkMode::values())->toBe(['onsite', 'remote', 'hybrid'])
        ->and(TenureTier::values())->toBe(['none', 'rising', 'established', 'veteran', 'pillar', 'legend']);
});
