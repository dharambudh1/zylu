<?php

declare(strict_types=1);

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('employees', static function (Blueprint $table): void {
            $table->uuid('id')->primary();
            $table->string('employee_code', 32)->unique();
            $table->string('photo_url', 2048)->nullable();
            $table->string('first_name', 80);
            $table->string('last_name', 80);
            $table->string('email', 255)->unique();
            $table->string('phone_number', 24)->nullable();
            $table->string('designation', 120);
            $table->string('department', 100)->index();
            $table->unsignedInteger('total_experience_months');
            $table->unsignedInteger('relevant_experience_months');
            $table->date('joining_date')->index();
            $table->date('resignation_date')->nullable();
            $table->date('relieving_date')->nullable();
            $table->string('employment_status', 32)->index();
            $table->string('employment_type', 32)->index();
            $table->string('work_location', 120)->nullable();
            $table->string('work_mode', 16)->nullable()->index();
            $table->text('notes')->nullable();
            $table->timestamp('client_updated_at')->nullable();
            $table->unsignedInteger('version')->default(1);
            $table->timestamps();
            $table->softDeletes();

            $table->index('updated_at');
            $table->index('deleted_at');
            $table->index(['employment_status', 'joining_date', 'deleted_at'], 'idx_employees_highlight');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('employees');
    }
};
