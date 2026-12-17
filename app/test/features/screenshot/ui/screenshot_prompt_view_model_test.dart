import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mitlio/core/repository_error.dart';
import 'package:mitlio/debug/fakes/fake_screenshot_events.dart';
import 'package:mitlio/features/feedback/ui/feedback_view_model.dart';
import 'package:mitlio/features/screenshot/data/screenshot_providers.dart';
import 'package:mitlio/features/screenshot/ui/screenshot_prompt_view_model.dart';
import 'package:mitlio_domain/mitlio_domain.dart';

import '../../../helpers/fake_app.dart';
import '../../../helpers/fake_platform.dart';

void main() {
  late FakeScreenshotEvents events;
  late FakeShareService share;

  ProviderContainer make({bool feedback = true}) {
    events = FakeScreenshotEvents();
    final app = FakeApp();
    share = app.share;
    final c = ProviderContainer(
      overrides: [
        ...app.overrides,
        screenshotEventsProvider.overrideWithValue(events),
        feedbackEntryVisibleProvider.overrideWithValue(feedback),
      ],
    );
    addTearDown(c.dispose);
    // The view model listens as long as somebody reads it (the host does).
    c.listen(screenshotPromptViewModelProvider, (_, _) {});
    return c;
  }

  Future<ScreenshotPrompt?> screenshot(ProviderContainer c) async {
    events.trigger();
    await Future<void>.delayed(Duration.zero);
    return c.read(screenshotPromptViewModelProvider);
  }

  test(
    'a screen with a result offers to share it as text, every time',
    () async {
      final c = make();
      c.read(shareOfferProvider.notifier).offer('Urlaub: Ben → Anna 12,40 €');
      final first = await screenshot(c);
      expect(first, isA<ScreenshotSharePrompt>());
      expect(
        (first! as ScreenshotSharePrompt).text,
        'Urlaub: Ben → Anna 12,40 €',
      );
      c.read(screenshotPromptViewModelProvider.notifier).clear(first);
      expect(await screenshot(c), isA<ScreenshotSharePrompt>());
    },
  );

  test('without a result: one feedback hint per run', () async {
    final c = make();
    final vm = c.read(screenshotPromptViewModelProvider.notifier);
    final first = await screenshot(c);
    expect(first, isA<ScreenshotFeedbackPrompt>());
    vm.clear(first!);
    expect(c.read(screenshotPromptViewModelProvider), isNull);
    expect(await screenshot(c), isNull);
  });

  test('a skipped feedback hint does not use up the one hint', () async {
    final c = make();
    final hint = (await screenshot(c))!;
    c.read(screenshotPromptViewModelProvider.notifier)
      ..clear(hint)
      ..feedbackHintSkipped();
    expect(await screenshot(c), isA<ScreenshotFeedbackPrompt>());
  });

  test('no feedback hint while feedback is not set up', () async {
    final c = make(feedback: false);
    expect(await screenshot(c), isNull);
  });

  test('a result beats the feedback hint', () async {
    final c = make();
    c.read(shareOfferProvider.notifier).offer('text');
    expect(await screenshot(c), isA<ScreenshotSharePrompt>());
  });

  test('share opens the share sheet with the offered text', () async {
    final c = make();
    final result = await c
        .read(screenshotPromptViewModelProvider.notifier)
        .share(const ScreenshotSharePrompt('Urlaub: Ben → Anna 12,40 €'));
    expect(result, isA<Ok<void, RepositoryError>>());
    expect(share.shared, ['Urlaub: Ben → Anna 12,40 €']);
  });

  test('share reports a failing share sheet', () async {
    final c = make();
    share.failWith = Exception('no share target');
    final result = await c
        .read(screenshotPromptViewModelProvider.notifier)
        .share(const ScreenshotSharePrompt('text'));
    expect(result, isA<Err<void, RepositoryError>>());
  });

  test('withdraw only drops its own offer', () {
    final c = make();
    c.read(shareOfferProvider.notifier)
      ..offer('new')
      ..withdraw('old');
    expect(c.read(shareOfferProvider), 'new');
    c.read(shareOfferProvider.notifier).withdraw('new');
    expect(c.read(shareOfferProvider), isNull);
  });
}
