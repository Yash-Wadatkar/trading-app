import 'package:flutter/scheduler.dart';

abstract interface class FrameScheduler {
  void scheduleOnce(VoidCallback callback);
}

/// Runs the callback just before the next frame is drawn, so anything it
/// changes appears on screen in that same frame.
class SchedulerFrameScheduler implements FrameScheduler {
  const SchedulerFrameScheduler();

  @override
  void scheduleOnce(VoidCallback callback) {
    SchedulerBinding.instance.scheduleFrameCallback((_) => callback());
  }
}
