<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Resources\EmployeeResource;
use App\Models\Employee;
use App\Services\EmployeeService;
use App\Services\EmployeeStatsService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Response;

class EmployeeLifecycleController
{
    public function __construct(
        private readonly EmployeeService $service,
        private readonly EmployeeStatsService $statsService,
    ) {}

    public function stats(): JsonResponse
    {
        return response()->json(['data' => $this->statsService->compute()]);
    }

    public function restore(string $employee): JsonResponse
    {
        $model = Employee::onlyTrashed()->find($employee);
        if ($model === null) {
            return response()->json(['message' => 'Trashed employee not found.'], 404);
        }

        $restored = $this->service->restore($model);

        return response()->json(['data' => new EmployeeResource($restored)]);
    }

    public function forceDestroy(string $employee): JsonResponse|Response
    {
        $model = Employee::withTrashed()->find($employee);
        if ($model === null) {
            return response()->json(['message' => 'Employee not found.'], 404);
        }

        $this->service->forceDelete($model);

        return response()->noContent();
    }
}
