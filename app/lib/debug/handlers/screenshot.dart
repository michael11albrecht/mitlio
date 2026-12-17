import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mitlio/debug/drive_types.dart';
import 'package:mitlio/debug/fakes/fake_screenshot_events.dart';
import 'package:mitlio/features/screenshot/data/screenshot_providers.dart';
import 'package:mitlio/features/screenshot/ui/screenshot_prompt_view_model.dart';

/// `ext.mitlio.screenshot.*` (keys without the `ext.mitlio.` prefix): a
/// screenshot cannot be taken from the harness, so `simulate` fires the same
/// event the OS sends and `state` reports which note it caused.
Map<String, DriveHandler> screenshotDriveHandlers(ProviderContainer c) => {
  'screenshot.simulate': (_) async {
    final events = c.read(screenshotEventsProvider);
    if (events is! FakeScreenshotEvents) {
      return invalidParams('real screenshot events are active');
    }
    events.trigger();
    // The stream delivers asynchronously.
    await Future<void>.delayed(Duration.zero);
    return _state(c);
  },
  'screenshot.state': (_) async => _state(c),
};

DriveResult _state(ProviderContainer c) {
  final prompt = c.read(screenshotPromptViewModelProvider);
  return {
    'prompt': switch (prompt) {
      null => 'none',
      ScreenshotSharePrompt() => 'share',
      ScreenshotFeedbackPrompt() => 'feedback',
    },
    'shareOffered': c.read(shareOfferProvider) != null,
  };
}
