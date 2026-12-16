import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mitlio/core/app.dart';
import 'package:mitlio/core/router.dart';
import 'package:mitlio/debug/fakes/fake_screenshot_events.dart';
import 'package:mitlio/features/feedback/ui/feedback_view_model.dart';
import 'package:mitlio/features/screenshot/data/screenshot_providers.dart';
import 'package:mitlio/features/screenshot/ui/screenshot_prompt_view_model.dart';
import 'package:mitlio/features/screenshot/ui/screenshot_share_offer.dart';

import '../../../helpers/fake_app.dart';
import '../../../helpers/fake_platform.dart';

String _location(ProviderContainer c) => c
    .read(routerProvider)
    .routerDelegate
    .currentConfiguration
    .last
    .matchedLocation;

void main() {
  late FakeScreenshotEvents events;
  late FakeShareService share;
  late ProviderContainer c;

  Future<void> open(WidgetTester tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale('de')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    events = FakeScreenshotEvents();
    final app = FakeApp();
    share = app.share;
    c = ProviderContainer(
      overrides: [
        ...app.overrides,
        screenshotEventsProvider.overrideWithValue(events),
        feedbackEntryVisibleProvider.overrideWithValue(true),
      ],
    );
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: c, child: const MitlioApp()),
    );
    await tester.pumpAndSettle();
  }

  Future<void> screenshot(WidgetTester tester) async {
    events.trigger();
    // Event delivery, then the build that shows the note, then its slide-in.
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  testWidgets('a result screen offers to share as text; no dialog', (
    tester,
  ) async {
    await open(tester);
    c.read(shareOfferProvider.notifier).offer('Urlaub: Ben → Anna 12,40 €');
    await screenshot(tester);
    expect(
      find.text('Lieber als Text teilen? Dann kann jeder es direkt lesen.'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
    await tester.tap(find.text('Teilen'));
    await tester.pump();
    expect(share.shared, ['Urlaub: Ben → Anna 12,40 €']);
  });

  testWidgets('a failing share sheet says so', (tester) async {
    await open(tester);
    share.failWith = Exception('no target');
    c.read(shareOfferProvider.notifier).offer('text');
    await screenshot(tester);
    await tester.tap(find.text('Teilen'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Teilen'), findsNothing);
  });

  testWidgets('elsewhere: feedback hint opens the feedback screen', (
    tester,
  ) async {
    await open(tester);
    await screenshot(tester);
    expect(find.text('Stimmt etwas nicht? Schreib uns kurz.'), findsOneWidget);
    await tester.tap(find.text('Feedback'));
    await tester.pumpAndSettle();
    expect(_location(c), '/settings/feedback');
  });

  testWidgets('on the feedback screen no hint, and it is not used up', (
    tester,
  ) async {
    await open(tester);
    c.read(routerProvider).go('/settings/feedback');
    await tester.pumpAndSettle();
    await screenshot(tester);
    expect(find.byType(SnackBar), findsNothing);
    c.read(routerProvider).go('/');
    await tester.pumpAndSettle();
    await screenshot(tester);
    expect(find.text('Stimmt etwas nicht? Schreib uns kurz.'), findsOneWidget);
  });

  testWidgets('the note goes away by itself', (tester) async {
    await open(tester);
    await screenshot(tester);
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect(c.read(screenshotPromptViewModelProvider), isNull);
  });

  testWidgets('ScreenshotShareOffer sets and withdraws the offer', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    Widget app(String? text) => UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        home: ScreenshotShareOffer(text: text, child: const Text('x')),
      ),
    );
    await tester.pumpWidget(app('a'));
    await tester.pump();
    expect(container.read(shareOfferProvider), 'a');
    await tester.pumpWidget(app('b'));
    await tester.pump();
    expect(container.read(shareOfferProvider), 'b');
    await tester.pumpWidget(app(null));
    await tester.pump();
    expect(container.read(shareOfferProvider), isNull);
    await tester.pumpWidget(app('c'));
    await tester.pump();
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    expect(container.read(shareOfferProvider), isNull);
  });
}
