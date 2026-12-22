<?php

declare(strict_types=1);

namespace App\Providers;

use Illuminate\Cache\RateLimiting\Limit;
use Illuminate\Database\Connection;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\RateLimiter;
use Illuminate\Support\ServiceProvider;

class AppServiceProvider extends ServiceProvider
{
    public function register(): void {}

    public function boot(): void
    {
        $this->configureRateLimiters();
        $this->configureSqliteWal();
    }

    private function configureRateLimiters(): void
    {
        $apiLimitRaw = config('zylu.rate_limit_api', 60);
        $authLimitRaw = config('zylu.rate_limit_auth', 5);
        $apiLimit = is_int($apiLimitRaw) ? $apiLimitRaw : 60;
        $authLimit = is_int($authLimitRaw) ? $authLimitRaw : 5;

        RateLimiter::for('api', static function (Request $request) use ($apiLimit): Limit {
            $rawKey = $request->user()?->getAuthIdentifier() ?? $request->ip();
            $key = is_int($rawKey) || is_string($rawKey) ? (string) $rawKey : 'guest';

            return Limit::perMinute($apiLimit)->by($key);
        });

        RateLimiter::for('auth', static function (Request $request) use ($authLimit): Limit {
            return Limit::perMinute($authLimit)->by((string) $request->ip());
        });
    }

    private function configureSqliteWal(): void
    {
        /** @var Connection $connection */
        $connection = DB::connection();
        if ($connection->getDriverName() === 'sqlite' && $connection->getDatabaseName() !== ':memory:') {
            $connection->statement('PRAGMA journal_mode = WAL;');
            $connection->statement('PRAGMA foreign_keys = ON;');
            $connection->statement('PRAGMA busy_timeout = 5000;');
        }
    }
}
