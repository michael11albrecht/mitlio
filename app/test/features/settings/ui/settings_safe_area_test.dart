import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mitlio/core/crash/crash_reporter.dart';
import 'package:mitlio/core/providers.dart';
import 'package:mitlio/features/profile/ui/profile_entry_view_model.dart';
import 'package:mitlio/features/settings/ui/settings_view.dart';

import '../../../helpers/bottom_inset.dart';

class _StubProfileEntry extends ProfileEntryViewModel {
  @override
  ProfileSummary build() => ProfileSummary.none;
}

void main() {
  expectClearsBottomInset(
    'settings',
    () => ProviderScope(
      overrides: [
        crashReporterProvider.overrideWithValue(
          CrashReporter(
            dsn: 'https://k@de.sentry.io/1',
            store: MemoryCrashReportingStore(),
          ),
        ),
        profileEntryViewModelProvider.overrideWith(_StubProfileEntry.new),
      ],
      child: const SettingsView(),
    ),
  );
}
