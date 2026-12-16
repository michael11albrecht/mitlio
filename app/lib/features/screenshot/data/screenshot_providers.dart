import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mitlio/features/screenshot/data/repositories/screenshot_repository.dart';
import 'package:mitlio/features/screenshot/data/services/screenshot_events.dart';

/// No detection by default; `main` overrides it on Android and iOS, DebugDrive
/// and tests with the fake.
final screenshotEventsProvider = Provider<ScreenshotEvents>(
  (ref) => const UnavailableScreenshotEvents(),
);

final screenshotRepositoryProvider = Provider<ScreenshotRepository>(
  (ref) => ServiceScreenshotRepository(ref.watch(screenshotEventsProvider)),
);
