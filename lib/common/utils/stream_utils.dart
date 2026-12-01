import 'dart:async';

/// Gives a new listener the current value straight away, then every change
/// after that.
///
/// Sending the current value and starting to listen happen in one step, so
/// a change can't arrive in between and get missed.
Stream<T> currentThenUpdates<T>(T Function() current, Stream<T> updates) {
  late final StreamController<T> controller;
  StreamSubscription<T>? subscription;
  controller = StreamController<T>(
    onListen: () {
      controller.add(current());
      subscription = updates.listen(controller.add);
    },
    onCancel: () => subscription?.cancel(),
  );
  return controller.stream;
}
