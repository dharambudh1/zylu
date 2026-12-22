import '../entities/employee.dart';
import '../entities/employee_filter.dart';
import '../entities/employee_stats.dart';
import '../entities/paginated_result.dart';

/// Offline-first employee repository contract.
abstract class EmployeeRepository {
  Stream<int> watchChanges();
  Future<PaginatedResult<Employee>> listEmployees(EmployeeFilter filter);
  Future<Employee?> getEmployeeById(String id);
  Future<EmployeeStats> getStats();
  Future<int> getPendingSyncCount();
  Future<bool> get isSessionExpired;

  Future<Employee> createEmployee(Employee employee);
  Future<Employee> updateEmployee(Employee employee);
  Future<Employee> softDeleteEmployee(String id);
  Future<Employee> restoreEmployee(String id);
  Future<void> forceDeleteEmployee(String id);

  Future<Employee?> syncEmployee(String id, {bool force = false});
  Future<int> syncPending({bool force = false});
  Future<int> pullAndMerge();
  void clearSessionExpiredFlag();
}
