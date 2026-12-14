import 'package:mitlio/features/expenses/ui/expenses_view.dart';

import '../../../helpers/bottom_inset.dart';
import 'expenses_fixtures.dart';

void main() {
  expectClearsBottomInset(
    'expenses',
    () => scopedExpenses(
      expensesStateOverride(sampleExpenses),
      const ExpensesView(groupId: 'g-1'),
    ),
  );
}
