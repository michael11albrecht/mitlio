import 'package:mitlio/features/rides/ui/rides_setup_view.dart';
import 'package:mitlio/features/rides/ui/rides_view.dart';
import 'package:mitlio/features/rides/ui/template_form_view.dart';
import 'package:mitlio/features/rides/ui/vehicle_form_view.dart';

import '../../../helpers/bottom_inset.dart';
import 'rides_fixtures.dart';

void main() {
  expectClearsBottomInset(
    'rides',
    () => scopedRides(
      ridesStateOverride(dataRides),
      const RidesView(groupId: 'g-1'),
    ),
  );
  expectClearsBottomInset(
    'rides setup',
    () => scopedRides(
      setupStateOverride(setupData),
      const RidesSetupView(groupId: 'g-1'),
    ),
  );
  expectClearsBottomInset(
    'vehicle form',
    () => scopedRides(
      vehicleFormOverride(vehicleFormReady()),
      const VehicleFormView(groupId: 'g-1'),
    ),
  );
  expectClearsBottomInset(
    'template form',
    () => scopedRides(
      templateFormOverride(templateFormReady()),
      const TemplateFormView(groupId: 'g-1'),
    ),
  );
}
