import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mitlio/features/profile/ui/my_cars_view.dart';
import 'package:mitlio_domain/mitlio_domain.dart';

import '../../../helpers/bottom_inset.dart';
import 'car_flow_support.dart';

void main() {
  expectClearsBottomInset('my cars', () {
    final fakes = CarFlowFakes();
    unawaited(
      fakes.cars.add(
        name: 'Golf',
        fuelType: FuelType.petrol,
        consumptionMilliPer100km: 6500,
      ),
    );
    return ProviderScope(overrides: fakes.overrides, child: const MyCarsView());
  }, height: 200);
}
