import 'dart:async';

import 'package:mitlio/features/screenshot/data/services/screenshot_events.dart';

/// Screenshots on demand for tests and DebugDrive (`screenshot.simulate`).
class FakeScreenshotEvents implements ScreenshotEvents {
  final _controller = StreamController<void>.broadcast();

  @override
  Stream<void> get events => _controller.stream;

  void trigger() => _controller.add(null);
}
