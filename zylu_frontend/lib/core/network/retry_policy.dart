import 'dart:math';

import '../constants/app_constants.dart';

/// Pure-Dart exponential backoff policy with bounded jitter and optional
/// `Retry-After` override for HTTP 429 responses.
class RetryPolicy {
  RetryPolicy({
    this.maxAttempts = AppConstants.maxRetryAttempts,
    this.baseDelay = AppConstants.retryBaseDelay,
    this.maxDelay = AppConstants.retryMaxDelay,
    this.jitterFactor = AppConstants.retryJitterFactor,
    Random? random,
  }) : assert(maxAttempts > 0, 'maxAttempts must be positive'),
       assert(jitterFactor >= 0 && jitterFactor <= 1, 'jitterFactor in [0, 1]'),
       _random = random ?? Random();

  final int maxAttempts;
  final Duration baseDelay;
  final Duration maxDelay;
  final double jitterFactor;
  final Random _random;

  bool shouldRetry(int failedAttempts) => failedAttempts < maxAttempts;

  Duration delayForAttempt(int attemptIndex, {Duration? retryAfter}) {
    if (retryAfter != null && retryAfter > Duration.zero) {
      return retryAfter > maxDelay ? maxDelay : retryAfter;
    }
    final safeAttempt = attemptIndex < 0 ? 0 : attemptIndex;
    final exponentialMs = baseDelay.inMilliseconds * pow(2, safeAttempt);
    final cappedMs = min(
      exponentialMs.toDouble(),
      maxDelay.inMilliseconds.toDouble(),
    );
    final jitterMs = cappedMs * jitterFactor * _random.nextDouble();
    return Duration(milliseconds: (cappedMs + jitterMs).round());
  }

  DateTime nextRetryAt({
    required int attemptIndex,
    Duration? retryAfter,
    DateTime? now,
  }) {
    final baseTime = now ?? DateTime.now().toUtc();
    return baseTime.add(delayForAttempt(attemptIndex, retryAfter: retryAfter));
  }
}
