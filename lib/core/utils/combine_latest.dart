import 'dart:async';

/// Emits a list with the latest value of every input stream, re-emitting
/// whenever any source emits (once all sources have produced a first value).
Stream<List<T>> combineLatest<T>(List<Stream<T>> streams) {
  if (streams.isEmpty) return Stream.value(<T>[]);

  final controller = StreamController<List<T>>();
  final latest = List<T?>.filled(streams.length, null);
  final hasValue = List<bool>.filled(streams.length, false);
  final subs = <StreamSubscription<T>>[];
  var open = streams.length;

  for (var i = 0; i < streams.length; i++) {
    final idx = i;
    subs.add(streams[i].listen(
      (event) {
        latest[idx] = event;
        hasValue[idx] = true;
        if (hasValue.every((h) => h)) {
          controller.add([for (final v in latest) v as T]);
        }
      },
      onError: controller.addError,
      onDone: () {
        open--;
        if (open == 0) controller.close();
      },
    ));
  }

  controller.onCancel = () async {
    for (final s in subs) {
      await s.cancel();
    }
  };

  return controller.stream;
}
