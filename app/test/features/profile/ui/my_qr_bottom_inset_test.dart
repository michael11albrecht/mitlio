import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mitlio/features/profile/ui/my_qr_view.dart';
import 'package:mitlio/features/profile/ui/my_qr_view_model.dart';

import '../../../helpers/bottom_inset.dart';

/// Fixed state: no repository is touched.
class _Stub extends MyQrViewModel {
  @override
  MyQrState build() => const MyQrLoaded(
    name: 'Anna Beispiel',
    payload: 'BCD\n002\n1\nSCT\n\nAnna\nDE89370400440532013000\n\n\n',
  );
}

void main() {
  expectClearsBottomInset(
    'my QR code',
    () => ProviderScope(
      overrides: [myQrViewModelProvider.overrideWith(_Stub.new)],
      child: const MyQrView(),
    ),
    height: 300,
  );
}
