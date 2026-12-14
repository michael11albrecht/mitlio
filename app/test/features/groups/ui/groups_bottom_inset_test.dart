import 'package:mitlio/features/groups/ui/archived_groups_view.dart';
import 'package:mitlio/features/groups/ui/groups_view.dart';
import 'package:mitlio/features/groups/ui/groups_view_model.dart';

import '../../../helpers/bottom_inset.dart';
import 'groups_fixtures.dart';

void main() {
  expectClearsBottomInset(
    'groups',
    () => scoped(
      groupsStateOverride(GroupsLoaded(sampleGroups)),
      const GroupsView(),
    ),
    height: 260,
  );
  expectClearsBottomInset(
    'archived groups',
    () => scoped(
      archivedStateOverride(GroupsLoaded(sampleGroups)),
      const ArchivedGroupsView(),
    ),
    height: 260,
  );
}
