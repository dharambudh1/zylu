import 'dart:async';

typedef SyncCallback = void Function();

/// Tracks in-flight sync locks and per-employee exponential backoff timers.
class EmployeeSyncScheduler {
  final Set<String> _inFlight = <String>{};
  final Map<String, Timer> _timers = <String, Timer>{};

  bool acquire(String employeeId) => _inFlight.add(employeeId);

  void release(String employeeId) {
    _inFlight.remove(employeeId);
  }

  void cancel(String employeeId) {
    _timers.remove(employeeId)?.cancel();
  }

  void schedule({
    required String employeeId,
    required Duration delay,
    required SyncCallback onRetry,
  }) {
    cancel(employeeId);
    _timers[employeeId] = Timer(delay, () {
      _timers.remove(employeeId);
      onRetry();
    });
  }

  void dispose() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _inFlight.clear();
  }
}
