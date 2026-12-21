import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mitlio/debug/fakes/fake_route_distance_service.dart';
import 'package:mitlio/features/fuel/data/repositories/fuel_providers.dart';
import 'package:mitlio/features/fuel/data/services/location_service.dart';
import 'package:mitlio/features/groups/data/repositories/groups_repository.dart';
import 'package:mitlio/features/routes/data/repositories/fake_places_repository.dart';
import 'package:mitlio/features/routes/data/repositories/route_providers.dart';
import 'package:mitlio/features/routes/ui/route_distance_view_model.dart';
import 'package:mitlio_domain/mitlio_domain.dart';

import '../../../helpers/fake_app.dart';
import '../../../helpers/pump_app.dart';
import '../../repo_test_support.dart';

const _here = 'Mein Standort';
const PlaceSuggestion _ka = FakeRouteDistanceService.karlsruhe;

void main() {
  group('view model', () {
    late FakeRouteDistanceService service;
    late FakeLocationService location;
    late ProviderContainer c;

    setUp(() {
      service = FakeRouteDistanceService();
      location = FakeLocationService(
        result: const LocationFound(lat: 48.9, lng: 8.4),
      );
      c = ProviderContainer(
        overrides: [
          routeDistanceServiceProvider.overrideWithValue(service),
          placesRepositoryProvider.overrideWithValue(FakePlacesRepository()),
          routeSearchDebounceProvider.overrideWithValue(Duration.zero),
          locationServiceProvider.overrideWithValue(location),
        ],
      );
      addTearDown(c.dispose);
      c.listen(routeDistanceViewModelProvider, (_, _) {});
    });

    RouteDistanceViewModel vm() =>
        c.read(routeDistanceViewModelProvider.notifier);
    RouteDistanceState state() => c.read(routeDistanceViewModelProvider);

    test('offered where the build can locate', () {
      expect(state().canLocate, isTrue);
    });

    test('not offered without a location plugin', () {
      final c2 = ProviderContainer(
        overrides: [
          routeDistanceServiceProvider.overrideWithValue(service),
          placesRepositoryProvider.overrideWithValue(FakePlacesRepository()),
        ],
      );
      addTearDown(c2.dispose);
      expect(c2.read(routeDistanceViewModelProvider).canLocate, isFalse);
    });

    test('the position becomes the start, asked precisely', () async {
      final place = await vm().useMyLocation(RouteField.start, label: _here);
      expect(place, const PlaceSuggestion(label: _here, lat: 48.9, lng: 8.4));
      expect(state().start, place);
      expect(state().locating, isNull);
      expect(state().locationProblem, isNull);
      expect(location.asked, 1);
      expect(location.lastPrecise, isTrue);
    });

    test('with the other end picked the distance follows', () async {
      service.distances[(a: _here, b: _ka.label)] = 12300;
      await vm().pick(RouteField.end, _ka);
      await vm().useMyLocation(RouteField.start, label: _here);
      await pumpEventQueue();
      expect(state().meters, isNotNull);
      expect(state().fill, isNotNull);
    });

    test('typing over it drops the pick again', () async {
      await vm().useMyLocation(RouteField.start, label: _here);
      vm().onTextChanged(RouteField.start, 'Karls');
      expect(state().start, isNull);
    });

    for (final (result, problem) in [
      (const LocationDenied(), LocationProblem.denied),
      (const LocationDeniedForever(), LocationProblem.blocked),
      (const LocationUnavailable(), LocationProblem.unavailable),
    ]) {
      test('${result.runtimeType} is reported, nothing is picked', () async {
        location.result = result;
        final place = await vm().useMyLocation(RouteField.end, label: _here);
        expect(place, isNull);
        expect(state().end, isNull);
        expect(state().locating, isNull);
        expect(state().locationProblem, problem);
      });
    }

    test('the next typing clears the problem', () async {
      location.result = const LocationDenied();
      await vm().useMyLocation(RouteField.end, label: _here);
      vm().onTextChanged(RouteField.end, 'K');
      expect(state().locationProblem, isNull);
    });
  });

  group('trip form', () {
    late FakeApp app;
    late Group pendeln;

    setUp(() async {
      app = FakeApp();
      app.location.result = const LocationFound(lat: 48.9, lng: 8.4);
      pendeln = ok(
        await app.groups.create(
          name: 'Pendeln',
          currency: Currency.eur,
          createdBy: 'dev',
        ),
      );
      for (final n in ['Anna', 'Ben']) {
        ok(await app.members.add(pendeln.id, name: n));
      }
    });

    void formTest(String name, Future<void> Function(WidgetTester) body) =>
        testWidgets(name, (tester) async {
          tester.view
            ..physicalSize = const Size(800, 2600)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await body(tester);
        });

    Future<void> openPanel(WidgetTester tester) async {
      await pumpMitlio(
        tester,
        app,
        location: '/groups/${pendeln.id}/trip',
        extra: [
          ...app.routeOverrides,
          locationServiceProvider.overrideWithValue(app.location),
        ],
      );
      await tester.tap(find.text('Start und Ziel eingeben, Strecke berechnen'));
      await tester.pumpAndSettle();
    }

    String text(WidgetTester tester, String label) => tester
        .widget<TextField>(find.widgetWithText(TextField, label))
        .controller!
        .text;

    formTest('"Mein Standort" fills the start and keeps the field editable', (
      tester,
    ) async {
      await openPanel(tester);
      expect(find.byIcon(Icons.my_location_outlined), findsNWidgets(2));
      await tester.tap(find.text(_here).first);
      await tester.pumpAndSettle();
      expect(text(tester, 'Start'), _here);
      expect(app.location.lastPrecise, isTrue);
      // The start has its place now: its button is gone, the end's stays.
      expect(find.byIcon(Icons.my_location_outlined), findsOneWidget);
    });

    formTest('start here, end typed: the distance fills in', (tester) async {
      app.route.distances[(
            a: _here,
            b: FakeRouteDistanceService.stuttgart.label,
          )] =
          88800;
      await openPanel(tester);
      await tester.tap(find.text(_here).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Ziel'), 'Stutt');
      await tester.pumpAndSettle();
      await tester.tap(find.text(FakeRouteDistanceService.stuttgart.label));
      await tester.pumpAndSettle();
      expect(find.text('88,8 km, Strecke über die Straße'), findsOneWidget);
      expect(
        app.route.calls,
        contains('distance:$_here>${FakeRouteDistanceService.stuttgart.label}'),
      );
    });

    formTest('permission denied says so and what to do', (tester) async {
      app.location.result = const LocationDenied();
      await openPanel(tester);
      await tester.tap(find.text(_here).first);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Ohne Freigabe für den Standort geht das nicht. '
          'Du kannst den Ort auch eintippen.',
        ),
        findsOneWidget,
      );
      expect(text(tester, 'Start'), isEmpty);
    });

    formTest('blocked for good points to the phone settings', (tester) async {
      app.location.result = const LocationDeniedForever();
      await openPanel(tester);
      await tester.tap(find.text(_here).first);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('in den Einstellungen deines Handys'),
        findsOneWidget,
      );
    });

    formTest('no position: asks to check that location is on', (tester) async {
      app.location.result = const LocationUnavailable();
      await openPanel(tester);
      await tester.tap(find.text(_here).first);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Prüfe, ob die Ortung an ist'),
        findsOneWidget,
      );
    });
  });
}
