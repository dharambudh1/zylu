<?php

declare(strict_types=1);

return [
    'timezone' => env('ZYLU_TIMEZONE', 'Asia/Kolkata'),
    'default_per_page' => (int) env('ZYLU_DEFAULT_PER_PAGE', 15),
    'max_per_page' => (int) env('ZYLU_MAX_PER_PAGE', 100),
    'rate_limit_api' => (int) env('ZYLU_RATE_LIMIT_API', 60),
    'rate_limit_auth' => (int) env('ZYLU_RATE_LIMIT_AUTH', 5),
    'cache_ttl_seconds' => (int) env('ZYLU_CACHE_TTL_SECONDS', 300),
    'demo_admin' => [
        'name' => (string) env('DEMO_ADMIN_NAME', 'Zylu Admin'),
        'email' => (string) env('DEMO_ADMIN_EMAIL', 'admin@zylu.local'),
        'password' => (string) env('DEMO_ADMIN_PASSWORD', 'Password@123'),
    ],
];
