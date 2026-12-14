import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mitlio/core/app.dart';
import 'package:mitlio/core/crash/crash_reporter.dart';
import 'package:mitlio/core/providers.dart';
import 'package:mitlio/core/theme/theme.dart';
import 'package:mitlio/features/profile/ui/profile_entry_view_model.dart';
import 'package:mitlio/features/settings/ui/settings_view.dart';
import 'package:mitlio/l10n/app_localizations.dart';

class _StubProfileEntry extends ProfileEntryViewModel {
  @override
  ProfileSummary build() => ProfileSummary.none;
}

/// A home-indicator style bottom inset, as on a notched iPhone.
const _bottomInset = 34.0;

void main() {
  testWidgets('settings: last row scrolls clear of the bottom system inset', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          crashReporterProvider.overrideWithValue(
            CrashReporter(
              dsn: 'https://k@de.sentry.io/1',
              store: MemoryCrashReportingStore(),
            ),
          ),
          profileEntryViewModelProvider.overrideWith(_StubProfileEntry.new),
        ],
        child: MaterialApp(
          theme: MitlioTheme.light,
          locale: const Locale('de'),
          localizationsDelegates: mitlioLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(bottom: _bottomInset),
              viewPadding: const EdgeInsets.only(bottom: _bottomInset),
            ),
            child: app!,
          ),
          home: const SettingsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Scroll to the very end.
    await tester.drag(find.byType(ListView), const Offset(0, -5000));
    await tester.pumpAndSettle();

    final limit = tester.view.physicalSize.height - _bottomInset;
    final contentBottom = [
      ...find.byType(ListTile).evaluate(),
      ...find.byType(Text).evaluate(),
    ].map((e) => tester.getRect(find.byWidget(e.widget)).bottom).reduce(max);

    expect(
      contentBottom,
      lessThanOrEqualTo(limit),
      reason: 'last row ends at $contentBottom, system inset starts at $limit',
    );
  });
}
