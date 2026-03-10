/// Limits how often an action can be performed within a time window.
class RateLimiter {
  RateLimiter({required this.minInterval});

  /// Minimum time between allowed calls.
  final Duration minInterval;

  DateTime? _lastCall;

  /// Returns true if enough time has passed since the last call.
  bool get canProceed {
    if (_lastCall == null) return true;
    return DateTime.now().difference(_lastCall!) >= minInterval;
  }

  /// Records that a call was made. Call this after performing the action.
  void recordCall() {
    _lastCall = DateTime.now();
  }

  /// Returns true if the action was allowed and [recordCall] was invoked.
  /// Call this before performing the action; if it returns true, proceed and
  /// the rate limit is already recorded.
  bool tryAcquire() {
    if (!canProceed) return false;
    recordCall();
    return true;
  }
}
