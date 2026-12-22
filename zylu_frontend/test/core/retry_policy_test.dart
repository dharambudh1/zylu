import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zylu_frontend/core/network/retry_policy.dart';

class _FixedRandom implements Random {
  _FixedRandom(this.value);
  final double value;
  @override
  bool nextBool() => value >= 0.5;
  @override
  double nextDouble() => value;
  @override
  int nextInt(int max) => 0;
}

void main() {
  test('computes exponential backoff with cap, jitter, and Retry-After', () {
    final policy = RetryPolicy(
      maxAttempts: 4,
      maxDelay: const Duration(seconds: 5),
      random: _FixedRandom(0.0),
    );

    expect(policy.shouldRetry(0), isTrue);
    expect(policy.shouldRetry(3), isTrue);
    expect(policy.shouldRetry(4), isFalse);

    expect(policy.delayForAttempt(-1), const Duration(seconds: 1));
    expect(policy.delayForAttempt(0), const Duration(seconds: 1));
    expect(policy.delayForAttempt(1), const Duration(seconds: 2));
    expect(policy.delayForAttempt(2), const Duration(seconds: 4));
    expect(policy.delayForAttempt(3), const Duration(seconds: 5));

    expect(
      policy.delayForAttempt(0, retryAfter: const Duration(seconds: 3)),
      const Duration(seconds: 3),
    );
    expect(
      policy.delayForAttempt(0, retryAfter: const Duration(seconds: 20)),
      const Duration(seconds: 5),
    );

    final jittered = RetryPolicy(
      baseDelay: const Duration(seconds: 2),
      maxDelay: const Duration(seconds: 10),
      random: _FixedRandom(1.0),
    );
    expect(jittered.delayForAttempt(0), const Duration(milliseconds: 2500));

    final now = DateTime.utc(2026, 12, 22);
    expect(
      policy.nextRetryAt(attemptIndex: 1, now: now),
      DateTime.utc(2026, 12, 22, 0, 0, 2),
    );
  });
}
