/// Network simulation modes for effortless offline-first & retry demos.
enum NetworkMode {
  /// Uses real device connectivity from `connectivity_plus`.
  auto,

  /// Forces online transmission attempts.
  online,

  /// Simulates total offline state (writes queue locally).
  offline,

  /// Randomly drops ~50% of requests to exercise exponential backoff retries.
  flaky,
}
