<?php

declare(strict_types=1);

namespace App\Http\Controllers\Api\V1;

use App\Http\Requests\ListEmployeesRequest;
use App\Http\Requests\StoreEmployeeRequest;
use App\Http\Requests\UpdateEmployeeRequest;
use App\Http\Resources\EmployeeResource;
use App\Models\Employee;
use App\Services\EmployeeQueryBuilder;
use App\Services\EmployeeService;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\AnonymousResourceCollection;

class EmployeeController
{
    public function __construct(
        private readonly EmployeeQueryBuilder $queryBuilder,
        private readonly EmployeeService $service,
    ) {}

    public function index(ListEmployeesRequest $request): AnonymousResourceCollection
    {
        $params = $request->toFilterParams();
        $paginator = $this->queryBuilder->build($params)->paginate($params->perPage);

        return EmployeeResource::collection($paginator);
    }

    public function show(Request $request, string $employee): JsonResponse
    {
        $withTrashed = $request->boolean('with_trashed');
        $query = $withTrashed ? Employee::withTrashed() : Employee::query();
        $model = $query->find($employee);

        if ($model === null) {
            return response()->json(['message' => 'Employee not found.'], 404);
        }

        return response()->json(['data' => new EmployeeResource($model)]);
    }

    public function store(StoreEmployeeRequest $request): JsonResponse
    {
        $result = $this->service->create($request->validated());
        $status = $result['created'] ? 201 : 200;

        return response()->json(['data' => new EmployeeResource($result['employee'])], $status);
    }

    public function update(UpdateEmployeeRequest $request, string $employee): JsonResponse
    {
        $model = Employee::query()->find($employee);
        if ($model === null) {
            return response()->json(['message' => 'Employee not found.'], 404);
        }

        $result = $this->service->update($model, $request->validated());
        if ($result['conflict']) {
            return response()->json([
                'message' => 'Conflict: server holds a newer version.',
                'data' => new EmployeeResource($result['employee']),
            ], 409);
        }

        return response()->json(['data' => new EmployeeResource($result['employee'])]);
    }

    public function destroy(string $employee): JsonResponse
    {
        $model = Employee::query()->find($employee);
        if ($model === null) {
            return response()->json(['message' => 'Employee not found.'], 404);
        }

        $deleted = $this->service->softDelete($model);

        return response()->json(['data' => new EmployeeResource($deleted)]);
    }
}
