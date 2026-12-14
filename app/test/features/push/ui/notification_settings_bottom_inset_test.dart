import 'package:mitlio/features/push/ui/notification_settings_view.dart';

import '../../../helpers/bottom_inset.dart';
import '../../groups/ui/groups_fixtures.dart';
import 'push_fixtures.dart';

void main() {
  expectClearsBottomInset(
    'notification settings',
    () => scoped(
      notificationSettingsOverride(
        notificationSettingsStates.firstWhere((s) => s.$1 == 'defaults').$2,
      ),
      const NotificationSettingsView(groupId: 'g1'),
    ),
    height: 300,
  );
}
