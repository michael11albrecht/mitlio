import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mitlio/core/repository_error.dart';
import 'package:mitlio/features/feedback/ui/feedback_view_model.dart';
import 'package:mitlio/features/screenshot/data/screenshot_providers.dart';
import 'package:mitlio/features/settle/data/repositories/settle_actions_providers.dart';

/// What the quiet note after a screenshot offers (never a dialog, plan §2.6).
sealed class ScreenshotPrompt {
  const ScreenshotPrompt();
}

/// "Share as text instead?" for a screen that has a shareable result.
final class ScreenshotSharePrompt extends ScreenshotPrompt {
  const ScreenshotSharePrompt(this.text);

  final String text;
}

/// "Something off? Tell us." Shown at most once per app run.
final class ScreenshotFeedbackPrompt extends ScreenshotPrompt {
  const ScreenshotFeedbackPrompt();
}

/// The text the current screen would share, or null when it has none. A
/// screen sets it while it shows a result (`ScreenshotShareOffer`).
final shareOfferProvider = NotifierProvider<ShareOfferNotifier, String?>(
  ShareOfferNotifier.new,
);

class ShareOfferNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void offer(String? text) {
    if (ref.mounted) state = text;
  }

  /// Only drops [text] itself, not an offer a newer screen has set since.
  void withdraw(String text) {
    if (ref.mounted && state == text) state = null;
  }
}

/// Turns a screenshot into at most one prompt: share as text where the screen
/// has a result, else a one-time feedback hint when feedback is set up.
final screenshotPromptViewModelProvider =
    NotifierProvider<ScreenshotPromptViewModel, ScreenshotPrompt?>(
      ScreenshotPromptViewModel.new,
    );

class ScreenshotPromptViewModel extends Notifier<ScreenshotPrompt?> {
  bool _feedbackHinted = false;

  @override
  ScreenshotPrompt? build() {
    final sub = ref
        .watch(screenshotRepositoryProvider)
        .screenshots
        .listen((_) => _onScreenshot());
    ref.onDispose(() => unawaited(sub.cancel()));
    return null;
  }

  void _onScreenshot() {
    final offer = ref.read(shareOfferProvider);
    if (offer != null) {
      state = ScreenshotSharePrompt(offer);
      return;
    }
    if (_feedbackHinted || !ref.read(feedbackEntryVisibleProvider)) return;
    _feedbackHinted = true;
    state = const ScreenshotFeedbackPrompt();
  }

  /// A feedback hint that was not shown (the user is on the feedback screen
  /// already) does not use up the one hint.
  void feedbackHintSkipped() => _feedbackHinted = false;

  /// Opens the share sheet with the offered text.
  Future<RepoResult<void>> share(ScreenshotSharePrompt prompt) =>
      ref.read(settleActionsRepositoryProvider).shareText(prompt.text);

  /// The note went away; forget it so the next screenshot can set a new one.
  void clear(ScreenshotPrompt prompt) {
    if (identical(state, prompt)) state = null;
  }
}
