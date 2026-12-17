import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mitlio/features/screenshot/ui/screenshot_prompt_view_model.dart';

/// Put on a screen that shows a shareable result: while it is on screen, a
/// screenshot offers to share [text] instead. A null [text] offers nothing.
class ScreenshotShareOffer extends ConsumerStatefulWidget {
  const ScreenshotShareOffer({
    required this.text,
    required this.child,
    super.key,
  });

  final String? text;
  final Widget child;

  @override
  ConsumerState<ScreenshotShareOffer> createState() =>
      _ScreenshotShareOfferState();
}

class _ScreenshotShareOfferState extends ConsumerState<ScreenshotShareOffer> {
  late final ShareOfferNotifier _offers = ref.read(
    shareOfferProvider.notifier,
  );
  String? _offered;

  void _sync() {
    final text = widget.text;
    if (text == _offered) return;
    final old = _offered;
    _offered = text;
    // Providers must not change while the tree builds.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (old != null) _offers.withdraw(old);
      if (text != null && text == _offered) _offers.offer(text);
    });
  }

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(ScreenshotShareOffer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    final old = _offered;
    if (old != null) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _offers.withdraw(old),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
