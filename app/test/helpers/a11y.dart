import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;
import 'package:mitlio/l10n/app_localizations.dart';

import 'themed_app.dart';

/// Runs [body] for de/en x light/dark x text scale 1.0/2.0 with a fresh pump
/// each, so long German and long English strings are both exercised.
void forEachMode(
  String description,
  Widget Function() child,
  Future<void> Function(WidgetTester tester, Brightness b, double scale) body,
) {
  for (final locale in const [Locale('de'), Locale('en')]) {
    for (final brightness in Brightness.values) {
      for (final scale in const [1.0, 2.0]) {
        testWidgets(
          '$description (${locale.languageCode}, ${brightness.name}, x$scale)',
          (tester) async {
            final semantics = tester.ensureSemantics();
            await tester.pumpWidget(
              themedApp(
                child(),
                brightness: brightness,
                textScale: scale,
                locale: locale,
              ),
            );
            await tester.pumpAndSettle();
            await body(tester, brightness, scale);
            semantics.dispose();
          },
        );
      }
    }
  }
}

/// The strings of the locale [forEachMode] pumped, so assertions on visible
/// text hold in every locale without hardcoding one language.
AppLocalizations l10nOf(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first));

/// Standard guideline set from plan §2.6.
Future<void> expectAccessible(WidgetTester tester) async {
  // Overflow or clipping errors (e.g. at text scale 2.0) surface as exceptions.
  expect(tester.takeException(), isNull);
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
}
