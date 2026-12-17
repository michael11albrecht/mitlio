import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitlio/debug/fakes/fake_screenshot_events.dart';
import 'package:mitlio/debug/handlers/screenshot.dart';
import 'package:mitlio/features/feedback/ui/feedback_view_model.dart';
import 'package:mitlio/features/screenshot/data/screenshot_providers.dart';
import 'package:mitlio/features/screenshot/ui/screenshot_prompt_view_model.dart';

void main() {
  test('simulate fires the event and reports the prompt', () async {
    final c = ProviderContainer(
      overrides: [
        screenshotEventsProvider.overrideWithValue(FakeScreenshotEvents()),
        feedbackEntryVisibleProvider.overrideWithValue(true),
      ],
    );
    addTearDown(c.dispose);
    c.listen(screenshotPromptViewModelProvider, (_, _) {});
    final h = screenshotDriveHandlers(c);
    expect((await h['screenshot.state']!({}))['prompt'], 'none');
    expect((await h['screenshot.simulate']!({}))['prompt'], 'feedback');
  });

  test('simulate refuses real screenshot events', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final result = await screenshotDriveHandlers(c)['screenshot.simulate']!({});
    expect(result['error'], 'invalid_params');
  });
}
