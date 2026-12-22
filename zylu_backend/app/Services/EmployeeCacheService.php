<?php

declare(strict_types=1);

namespace App\Services;

use Closure;
use Illuminate\Support\Facades\Cache;

/**
 * Version-keyed TTL cache that works identically on array, file, database,
 * and redis drivers without relying on driver-specific cache tags.
 */
final class EmployeeCacheService
{
    private const string VERSION_KEY = 'zylu:employees:cache_version';

    public function ttlSeconds(): int
    {
        $raw = config('zylu.cache_ttl_seconds', 300);

        return is_int($raw) && $raw > 0 ? $raw : 300;
    }

    public function currentVersion(): int
    {
        $raw = Cache::get(self::VERSION_KEY, 1);

        return is_int($raw) && $raw > 0 ? $raw : 1;
    }

    public function makeKey(string $scope, string $identifier): string
    {
        return sprintf('zylu:employees:v%d:%s:%s', $this->currentVersion(), $scope, sha1($identifier));
    }

    /**
     * @template T
     *
     * @param Closure(): T $resolver
     * @return T
     */
    public function remember(string $scope, string $identifier, Closure $resolver): mixed
    {
        $key = $this->makeKey($scope, $identifier);

        return Cache::remember($key, $this->ttlSeconds(), $resolver);
    }

    public function invalidateAll(): void
    {
        $next = $this->currentVersion() + 1;
        Cache::forever(self::VERSION_KEY, $next);
    }
}
