<?php

declare(strict_types=1);

use App\Models\User;
use Illuminate\Support\Facades\Hash;

it('authenticates valid credentials, returns me, and revokes token on logout', function (): void {
    User::factory()->create([
        'name' => 'Admin',
        'email' => 'admin@zylu.local',
        'password' => Hash::make('Password@123'),
    ]);

    $login = $this->postJson('/api/v1/auth/login', [
        'email' => 'ADMIN@zylu.local',
        'password' => 'Password@123',
    ])->assertOk()->assertJsonStructure(['token', 'user' => ['id', 'name', 'email']]);

    $token = $login->json('token');

    $this->withToken($token)
        ->getJson('/api/v1/auth/me')
        ->assertOk()
        ->assertJsonPath('user.email', 'admin@zylu.local');

    $this->withToken($token)
        ->postJson('/api/v1/auth/logout')
        ->assertOk();

    $this->app['auth']->forgetGuards();

    $this->withToken($token)
        ->getJson('/api/v1/auth/me')
        ->assertUnauthorized();
});

it('rejects invalid credentials and unauthenticated requests', function (): void {
    User::factory()->create([
        'email' => 'admin@zylu.local',
        'password' => Hash::make('CorrectPass'),
    ]);

    $this->postJson('/api/v1/auth/login', [
        'email' => 'admin@zylu.local',
        'password' => 'WrongPass',
    ])->assertUnauthorized();

    $this->getJson('/api/v1/employees')->assertUnauthorized();
});

it('rate limits excessive login attempts with 429', function (): void {
    for ($i = 0; $i < 5; $i++) {
        $this->postJson('/api/v1/auth/login', [
            'email' => 'nobody@zylu.local',
            'password' => 'nope',
        ])->assertUnauthorized();
    }

    $this->postJson('/api/v1/auth/login', [
        'email' => 'nobody@zylu.local',
        'password' => 'nope',
    ])->assertStatus(429);
});
