import 'package:mitlio/features/screenshot/data/services/screenshot_events.dart';

/// Screenshot events for ViewModels (they must not touch services).
abstract interface class ScreenshotRepository {
  Stream<void> get screenshots;
}

class ServiceScreenshotRepository implements ScreenshotRepository {
  const ServiceScreenshotRepository(this._events);

  final ScreenshotEvents _events;

  @override
  Stream<void> get screenshots => _events.events;
}
