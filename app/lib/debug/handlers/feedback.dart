import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mitlio/debug/drive_types.dart';
import 'package:mitlio/debug/fakes/fake_feedback_service.dart';
import 'package:mitlio/features/feedback/data/feedback_providers.dart';
import 'package:mitlio/features/feedback/ui/feedback_view_model.dart';
import 'package:mitlio_domain/mitlio_domain.dart';

/// A 1x1 PNG: the default picture of `feedback.addScreenshot`.
final Uint8List _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAE'
  'hQGAhKmMIQAAAABJRU5ErkJggg==',
);

/// `ext.mitlio.feedback.*` (ADR-29, P7-T10; keys without the `ext.mitlio.`
/// prefix): thin wrappers over `FeedbackViewModel`, the commands the form
/// uses. Nothing here talks to the network except `feedback.submit`, which
/// goes through the same repository the screen uses.
Map<String, DriveHandler> feedbackDriveHandlers(ProviderContainer c) {
  FeedbackViewModel vm() => c.read(feedbackViewModelProvider.notifier);
  DriveResult state() => c.read(feedbackViewModelProvider).toJson();

  return {
    'feedback.available': (_) async => {
      'availability':
          (await c
                  .read(
                    feedbackRepositoryProvider,
                  )
                  .availability())
              .name,
    },
    'feedback.state': (_) async => state(),
    'feedback.setBackend': (p) async => _setBackend(c, p),
    'feedback.draft': (p) async {
      final type = p['type'];
      if (type != null) {
        final parsed = FeedbackType.values.asNameMap()[type];
        if (parsed == null) return invalidParams('unknown type: $type');
        vm().setType(parsed);
      }
      final message = p['message'];
      if (message != null) vm().setMessage(message);
      final email = p['email'];
      if (email != null) vm().setEmail(email);
      final diagnostics = p['diagnostics'];
      if (diagnostics != null) {
        vm().setIncludeDiagnostics(include: diagnostics == 'true');
      }
      return state();
    },
    'feedback.diagnostics': (_) async => {
      ...c.read(feedbackDiagnosticsProvider).toJson(),
      'preview': c.read(feedbackDiagnosticsProvider).preview,
    },
    'feedback.addScreenshot': (p) async {
      final data = p['data'];
      final bytes = data == null ? _pixel : base64Decode(data);
      final result = vm().addPicked([FeedbackScreenshot(bytes)]);
      return switch (result) {
        Ok() => state(),
        Err(:final error) => _driveError(error),
      };
    },
    'feedback.removeScreenshot': (p) async {
      final index = int.tryParse(p['index'] ?? '');
      if (index == null) return invalidParams('index must be an integer');
      vm().removeScreenshot(index);
      return state();
    },
    'feedback.submit': (p) async {
      final result = await vm().submit(locale: p['locale'] ?? 'de');
      return switch (result) {
        Ok() => {'sent': true, ...state()},
        Err(:final error) => _driveError(error),
      };
    },
    'feedback.reset': (_) async {
      vm().reset();
      return state();
    },
  };
}

/// The `{error, message}` convention: `invalid_params` (the content was
/// refused), `rate_limited`, `unavailable` (not set up) or `internal`
/// (offline, server down, picker).
DriveResult _driveError(FeedbackError error) => {
  'error': switch (error) {
    FeedbackRejected() => 'invalid_params',
    FeedbackRateLimited() || FeedbackBusy() => 'rate_limited',
    FeedbackUnavailable() => 'unavailable',
    FeedbackOffline() ||
    FeedbackServerDown() ||
    FeedbackPickFailed() => 'internal',
  },
  'message': error.toString(),
};

/// `feedback.setBackend`: steers the fake backend of debug builds
/// (`availability`: available, unavailable, unknown; `fail`: none,
/// rate_limited with `retryMinutes`, offline, server_down, unavailable,
/// rejected). Refused with `conflict` when a real backend is configured.
DriveResult _setBackend(ProviderContainer c, Map<String, String> p) {
  final service = c.read(feedbackServiceProvider);
  final availability = p['availability'];
  final fail = p['fail'];
  if (availability == null && fail == null) {
    return invalidParams('give availability and/or fail');
  }
  final parsed = availability == null
      ? null
      : FeedbackAvailability.values.asNameMap()[availability];
  if (availability != null && parsed == null) {
    return invalidParams('unknown availability: $availability');
  }
  final minutes = int.tryParse(p['retryMinutes'] ?? '');
  if (p['retryMinutes'] != null && minutes == null) {
    return invalidParams('retryMinutes must be an integer');
  }
  final errors = <String, FeedbackError?>{
    'none': null,
    'rate_limited': FeedbackRateLimited(
      minutes == null ? null : Duration(minutes: minutes),
    ),
    'offline': const FeedbackOffline(),
    'server_down': const FeedbackServerDown(),
    'unavailable': const FeedbackUnavailable(),
    'rejected': const FeedbackRejected('invalid'),
  };
  if (fail != null && !errors.containsKey(fail)) {
    return invalidParams('unknown fail: $fail');
  }
  if (service is! FakeFeedbackService) {
    return {
      'error': 'conflict',
      'message': 'a real feedback backend is configured',
    };
  }
  if (parsed != null) {
    service.availabilityResult = parsed;
    // The Settings row watches this probe; ask again.
    c.invalidate(feedbackAvailabilityProvider);
  }
  if (fail != null) service.failWith = errors[fail];
  return {
    'availability': service.availabilityResult.name,
    'fail': fail ?? (service.failWith == null ? 'none' : 'set'),
  };
}
