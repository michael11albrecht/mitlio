import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mitlio/features/settings/ui/delete_my_data_view.dart';
import 'package:mitlio/features/settings/ui/delete_my_data_view_model.dart';
import 'package:mitlio/features/settings/ui/licenses_view.dart';

import '../../../helpers/bottom_inset.dart';
import 'delete_my_data_fixtures.dart';

void main() {
  expectClearsBottomInset(
    'delete my data',
    () => ProviderScope(
      overrides: [
        deleteMyDataViewModelProvider.overrideWith(
          () => StubDeleteMyDataViewModel(const DeleteMyDataState()),
        ),
      ],
      child: const DeleteMyDataView(),
    ),
  );
  expectClearsBottomInset(
    'licenses',
    () => const LicensesView(),
    height: 260,
  );
}
