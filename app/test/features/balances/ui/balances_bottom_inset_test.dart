import 'package:mitlio/features/balances/ui/balances_view.dart';

import '../../../helpers/bottom_inset.dart';
import 'balances_fixtures.dart';

void main() {
  expectClearsBottomInset(
    'balances',
    () => scopedBalances(
      balancesStateOverride(sampleBalances),
      const BalancesView(groupId: 'g-1'),
    ),
  );
}
