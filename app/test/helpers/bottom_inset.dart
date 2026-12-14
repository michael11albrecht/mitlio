import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show ButtonStyleButton, Card, ListTile;

import 'themed_app.dart';

/// A home-indicator style bottom inset, as on a notched iPhone.
const simulatedBottomInset = 34.0;

/// Pumps [child] with a simulated [simulatedBottomInset] system inset on a
/// short screen, scrolls the first scrollable to its very end and expects the
/// last visible text, list tile, card or button to end above the inset.
///
/// Guards the "last row hides under the home indicator" defect: a scrollable
/// with explicit padding must add the bottom inset (`Spacing.screenOf`).
///
/// [height] is the simulated screen height; shrink it for views whose fixture
/// is short.
void expectClearsBottomInset(
  String description,
  Widget Function() child, {
  double height = 500,
}) {
  testWidgets('$description: scrolls clear of the bottom system inset', (
    tester,
  ) async {
    tester.view.physicalSize = Size(390, height);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      themedApp(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(bottom: simulatedBottomInset),
              viewPadding: const EdgeInsets.only(bottom: simulatedBottomInset),
            ),
            child: child(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byType(Scrollable).first;
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(
      position.maxScrollExtent,
      greaterThan(0),
      reason:
          'the fixture must overflow the screen, or the test proves nothing',
    );
    // Lazy lists refine their extent while scrolling: jump until stable.
    for (var i = 0; i < 3; i++) {
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
    }

    final limit = tester.view.physicalSize.height - simulatedBottomInset;
    // Text alone is not enough: a card's text ends well above the card, which
    // could still hide under the inset.
    final contentBottom = [
      for (final type in const [Text, ListTile, Card, ButtonStyleButton])
        ...find
            .descendant(of: scrollable, matching: find.byType(type))
            .evaluate(),
    ].map((e) => tester.getRect(find.byWidget(e.widget)).bottom).reduce(max);

    expect(
      contentBottom,
      lessThanOrEqualTo(limit),
      reason: 'last row ends at $contentBottom, system inset starts at $limit',
    );
  });
}
