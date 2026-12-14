import 'package:mitlio/features/statistics/ui/statistics_view.dart';

import '../../../helpers/bottom_inset.dart';
import 'statistics_fixtures.dart';

void main() {
  expectClearsBottomInset(
    'statistics',
    () => scopedStatistics(
      statisticsStateOverride(sampleStatistics),
      const StatisticsView(groupId: 'g-1'),
    ),
  );
}
