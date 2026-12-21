import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mitlio/core/keyboard.dart';
import 'package:mitlio/core/theme/theme.dart';
import 'package:mitlio/l10n/app_localizations.dart';

/// Height of the "Fertig" bar above the iOS number pad.
const numberPadDoneBarHeight = 48.0;

/// Whether the "Fertig" bar is on screen right now ([NumberPadDoneInset]
/// makes room for it).
final ValueNotifier<bool> numberPadDoneBarActive = ValueNotifier(false);

/// The iOS number pad has no return key. While a field inside [child] has
/// focus on iOS, this shows a "Fertig" bar right above the keyboard that
/// closes it. Other platforms have their own done key, so nothing is shown.
/// Wrap every numeric [TextField] in it.
class NumberPadDone extends StatefulWidget {
  const NumberPadDone({required this.child, super.key});

  final Widget child;

  @override
  State<NumberPadDone> createState() => _NumberPadDoneState();
}

class _NumberPadDoneState extends State<NumberPadDone> {
  OverlayEntry? _entry;

  void _onFocus(bool focused) {
    if (focused && defaultTargetPlatform == TargetPlatform.iOS) {
      if (_entry != null) return;
      final overlay = Overlay.maybeOf(context);
      if (overlay == null) return;
      _entry = OverlayEntry(builder: (_) => const _DoneBar());
      overlay.insert(_entry!);
      numberPadDoneBarActive.value = true;
    } else {
      _hide();
    }
  }

  void _hide() {
    if (_entry == null) return;
    _entry!.remove();
    _entry!.dispose();
    _entry = null;
    numberPadDoneBarActive.value = false;
  }

  @override
  void dispose() {
    // The tree is being torn down: listeners must not rebuild right now.
    if (_entry != null) {
      _entry!.remove();
      _entry!.dispose();
      _entry = null;
      SchedulerBinding.instance.addPostFrameCallback(
        (_) => numberPadDoneBarActive.value = false,
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: _onFocus,
    child: widget.child,
  );
}

class _DoneBar extends StatelessWidget {
  const _DoneBar();

  @override
  Widget build(BuildContext context) {
    // The keyboard itself: [NumberPadDoneInset] adds the bar to the
    // MediaQuery insets below it, which must not move the bar up again.
    final inset = MediaQueryData.fromView(View.of(context)).viewInsets.bottom;
    // No on-screen keyboard (hardware keyboard, simulator): no bar.
    if (inset <= 0) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Positioned(
      left: 0,
      right: 0,
      bottom: inset,
      child: Material(
        color: scheme.surfaceContainerHigh,
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
            child: TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                tapTargetSize: MaterialTapTargetSize.padded,
              ),
              onPressed: dismissKeyboard,
              child: Text(AppLocalizations.of(context).keyboardDone),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wraps the app: while the "Fertig" bar is up, the keyboard insets grow by
/// the bar's height, so a screen's bottom button ("Weiter", "Speichern")
/// stays above the bar instead of under it.
class NumberPadDoneInset extends StatelessWidget {
  const NumberPadDoneInset({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: numberPadDoneBarActive,
    child: child,
    builder: (context, active, child) {
      final media = MediaQuery.of(context);
      if (!active || media.viewInsets.bottom <= 0) return child!;
      return MediaQuery(
        data: media.copyWith(
          viewInsets: media.viewInsets.copyWith(
            bottom: media.viewInsets.bottom + numberPadDoneBarHeight,
          ),
        ),
        child: child!,
      );
    },
  );
}
