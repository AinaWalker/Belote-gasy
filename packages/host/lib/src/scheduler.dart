import 'dart:async';

/// A scheduled callback that can be cancelled.
abstract interface class Scheduled {
  void cancel();
}

/// The host's clock: the current time and delayed callbacks. The real one uses
/// `dart:async` timers; tests use [FakeScheduler] to move time by hand.
abstract interface class Scheduler {
  /// Milliseconds since the Unix epoch.
  int now();

  Scheduled after(Duration delay, void Function() callback);
}

/// The real clock.
class RealScheduler implements Scheduler {
  const RealScheduler();

  @override
  int now() => DateTime.now().millisecondsSinceEpoch;

  @override
  Scheduled after(Duration delay, void Function() callback) =>
      _TimerScheduled(Timer(delay, callback));
}

class _TimerScheduled implements Scheduled {
  _TimerScheduled(this._timer);

  final Timer _timer;

  @override
  void cancel() => _timer.cancel();
}

/// A clock for tests: time only moves when [advance] is called, and due
/// callbacks run in order, including those scheduled while advancing.
class FakeScheduler implements Scheduler {
  FakeScheduler({int start = 1764190000000}) : _now = start;

  int _now;
  final List<_FakeScheduled> _pending = [];
  int _order = 0;

  @override
  int now() => _now;

  @override
  Scheduled after(Duration delay, void Function() callback) {
    final scheduled = _FakeScheduled(
      _now + delay.inMilliseconds,
      _order++,
      callback,
    );
    _pending.add(scheduled);
    return scheduled;
  }

  /// Moves time forward by [duration], running every callback that falls due.
  void advance(Duration duration) {
    final end = _now + duration.inMilliseconds;
    while (true) {
      _pending.removeWhere((s) => s.cancelled);
      final due = _pending.where((s) => s.at <= end).toList()
        ..sort(
          (a, b) =>
              a.at != b.at ? a.at.compareTo(b.at) : a.order.compareTo(b.order),
        );
      if (due.isEmpty) break;
      final next = due.first;
      _pending.remove(next);
      _now = next.at;
      next.callback();
    }
    _now = end;
  }
}

class _FakeScheduled implements Scheduled {
  _FakeScheduled(this.at, this.order, this.callback);

  final int at;
  final int order;
  final void Function() callback;
  bool cancelled = false;

  @override
  void cancel() => cancelled = true;
}
