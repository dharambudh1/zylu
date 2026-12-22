<?php

declare(strict_types=1);

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $adminEmail = config('zylu.demo_admin.email');
        $adminName = config('zylu.demo_admin.name');
        $adminPassword = config('zylu.demo_admin.password');

        User::query()->updateOrCreate(
            ['email' => is_string($adminEmail) ? $adminEmail : 'admin@zylu.local'],
            [
                'name' => is_string($adminName) ? $adminName : 'Zylu Admin',
                'password' => Hash::make(is_string($adminPassword) ? $adminPassword : 'Password@123'),
            ],
        );

        $this->call([
            EmployeeSeeder::class,
        ]);
    }
}
