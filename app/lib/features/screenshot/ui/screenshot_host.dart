import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mitlio/core/router.dart';
import 'package:mitlio/features/screenshot/ui/screenshot_prompt_view_model.dart';
import 'package:mitlio/l10n/app_localizations.dart';
import 'package:mitlio_domain/mitlio_domain.dart';

const _feedbackPath = '/settings/feedback';

/// Wraps the app (`MaterialApp.builder`): after a screenshot, a short snack bar
/// offers to share the result as text or to send feedback. It never blocks,
/// never asks for a permission, and goes away by itself.
class ScreenshotHost extends ConsumerWidget {
  const ScreenshotHost({required this.child, super.key});

  final Widget child;

  void _show(
    BuildContext context,
    WidgetRef ref,
    ScreenshotPrompt prompt,
  ) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(screenshotPromptViewModelProvider.notifier);
    final router = ref.read(routerProvider);
    final String text;
    final String label;
    final VoidCallback onPressed;
    switch (prompt) {
      case ScreenshotSharePrompt():
        text = l10n.screenshotSharePrompt;
        label = l10n.screenshotShareAction;
        onPressed = () => unawaited(_share(messenger, l10n, vm, prompt));
      case ScreenshotFeedbackPrompt():
        final here =
            router.routerDelegate.currentConfiguration.last.matchedLocation;
        if (here == _feedbackPath) {
          vm
            ..feedbackHintSkipped()
            ..clear(prompt);
          return;
        }
        text = l10n.screenshotFeedbackPrompt;
        label = l10n.screenshotFeedbackAction;
        onPressed = () => unawaited(router.push<void>(_feedbackPath));
    }
    messenger.hideCurrentSnackBar();
    final shown = messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        persist: false,
        duration: const Duration(seconds: 6),
        action: SnackBarAction(label: label, onPressed: onPressed),
      ),
    );
    unawaited(shown.closed.then((_) => vm.clear(prompt)));
  }

  Future<void> _share(
    ScaffoldMessengerState messenger,
    AppLocalizations l10n,
    ScreenshotPromptViewModel vm,
    ScreenshotSharePrompt prompt,
  ) async {
    final result = await vm.share(prompt);
    if (result is Err) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.shareFailed)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(screenshotPromptViewModelProvider, (previous, next) {
      if (next != null && !identical(previous, next)) {
        _show(context, ref, next);
      }
    });
    return child;
  }
}
