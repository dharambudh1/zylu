<?php

declare(strict_types=1);

namespace App\Enums;

enum TenureTier: string
{
    case None = 'none';
    case Rising = 'rising';
    case Established = 'established';
    case Veteran = 'veteran';
    case Pillar = 'pillar';
    case Legend = 'legend';

    /**
     * @return list<string>
     */
    public static function values(): array
    {
        return array_map(static fn (self $case): string => $case->value, self::cases());
    }
}
