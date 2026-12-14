import 'package:mitlio/features/settle/ui/settle_view.dart';

import '../../../helpers/bottom_inset.dart';
import 'settle_fixtures.dart';

void main() {
  expectClearsBottomInset(
    'settle',
    () => scopedSettle(
      settleStateOverride(sampleSettle),
      const SettleView(groupId: 'g-1'),
    ),
  );
}
