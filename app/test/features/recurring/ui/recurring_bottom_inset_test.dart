import 'package:mitlio/features/recurring/ui/recurring_view.dart';

import '../../../helpers/bottom_inset.dart';
import 'recurring_fixtures.dart';

void main() {
  expectClearsBottomInset(
    'recurring',
    () => scopedRecurring(
      sampleRecurring,
      const RecurringView(groupId: 'g-1'),
    ),
    height: 260,
  );
}
