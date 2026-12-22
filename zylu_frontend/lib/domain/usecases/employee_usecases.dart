import '../entities/employee.dart';
import '../entities/employee_filter.dart';
import '../entities/employee_stats.dart';
import '../entities/paginated_result.dart';
import '../repositories/employee_repository.dart';

class ListEmployeesUseCase {
  const ListEmployeesUseCase(this._repository);
  final EmployeeRepository _repository;

  Future<PaginatedResult<Employee>> call(EmployeeFilter filter) =>
      _repository.listEmployees(filter);
}

class GetEmployeeUseCase {
  const GetEmployeeUseCase(this._repository);
  final EmployeeRepository _repository;

  Future<Employee?> call(String id) => _repository.getEmployeeById(id);
}

class GetEmployeeStatsUseCase {
  const GetEmployeeStatsUseCase(this._repository);
  final EmployeeRepository _repository;

  Future<EmployeeStats> call() => _repository.getStats();
}

class SaveEmployeeUseCase {
  const SaveEmployeeUseCase(this._repository);
  final EmployeeRepository _repository;

  Future<Employee> call(Employee employee, {required bool isNew}) => isNew
      ? _repository.createEmployee(employee)
      : _repository.updateEmployee(employee);
}

class SoftDeleteEmployeeUseCase {
  const SoftDeleteEmployeeUseCase(this._repository);
  final EmployeeRepository _repository;

  Future<Employee> call(String id) => _repository.softDeleteEmployee(id);
}

class RestoreEmployeeUseCase {
  const RestoreEmployeeUseCase(this._repository);
  final EmployeeRepository _repository;

  Future<Employee> call(String id) => _repository.restoreEmployee(id);
}

class ForceDeleteEmployeeUseCase {
  const ForceDeleteEmployeeUseCase(this._repository);
  final EmployeeRepository _repository;

  Future<void> call(String id) => _repository.forceDeleteEmployee(id);
}
