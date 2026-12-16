import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mitlio/core/logging.dart';
import 'package:mitlio/core/providers.dart';
import 'package:mitlio/core/router.dart';
import 'package:mitlio/debug/debug_data_control.dart';
import 'package:mitlio/debug/debug_snapshots.dart';
import 'package:mitlio/debug/drive_types.dart';
import 'package:mitlio/debug/handlers/auth.dart';
import 'package:mitlio/debug/handlers/balances.dart';
import 'package:mitlio/debug/handlers/connections.dart';
import 'package:mitlio/debug/handlers/expense_history.dart';
import 'package:mitlio/debug/handlers/expenses.dart';
import 'package:mitlio/debug/handlers/export.dart';
import 'package:mitlio/debug/handlers/feedback.dart';
import 'package:mitlio/debug/handlers/fuel.dart';
import 'package:mitlio/debug/handlers/groups.dart';
import 'package:mitlio/debug/handlers/join.dart';
import 'package:mitlio/debug/handlers/my_qr.dart';
import 'package:mitlio/debug/handlers/payment.dart';
import 'package:mitlio/debug/handlers/personal.dart';
import 'package:mitlio/debug/handlers/profile_photo.dart';
import 'package:mitlio/debug/handlers/push.dart';
import 'package:mitlio/debug/handlers/rare_flows.dart';
import 'package:mitlio/debug/handlers/recurring.dart';
import 'package:mitlio/debug/handlers/rides.dart';
import 'package:mitlio/debug/handlers/routes.dart';
import 'package:mitlio/debug/handlers/screenshot.dart';
import 'package:mitlio/debug/handlers/settle.dart';
import 'package:mitlio/debug/handlers/setup.dart';
import 'package:mitlio/debug/handlers/share.dart';
import 'package:mitlio/debug/handlers/statistics.dart';
import 'package:mitlio/debug/handlers/support.dart';
import 'package:mitlio/debug/handlers/sync.dart';
import 'package:mitlio/debug/handlers/trips.dart';

export 'package:mitlio/debug/debug_data_control.dart';
export 'package:mitlio/debug/debug_snapshots.dart';
export 'package:mitlio/debug/drive_types.dart';

/// Build identifier injected with `--dart-define=BUILD_SHA=<sha>`.
const buildSha = String.fromEnvironment('BUILD_SHA', defaultValue: 'dev');

/// App version reported by `ext.mitlio.ping`.
const appVersion = '0.1.0';

/// Builds the handler table (keys without the `ext.mitlio.` prefix).
Map<String, DriveHandler> buildDriveHandlers({
  required ErrorSink errors,
  required GoRouter router,
  required DebugDataControl data,
  required DebugSnapshotRegistry snapshots,
  String version = appVersion,
  String sha = buildSha,
}) {
  String location() => router.routeInformationProvider.value.uri.toString();
  return {
    'ping': (_) async => {'version': version, 'buildSha': sha},
    'reset': (_) async {
      await data.wipe();
      return {'ok': true};
    },
    'seed': (p) async {
      final scenario = p['scenario'];
      if (scenario == null || scenario.isEmpty) {
        return invalidParams('missing param: scenario');
      }
      return data.seed(scenario);
    },
    'state': (p) async {
      final screen = p['screen'];
      if (screen == null) {
        return {'route': location(), 'screens': snapshots.screens.toList()};
      }
      final snap = snapshots.snapshot(screen);
      if (snap == null) return invalidParams('unknown screen: $screen');
      return {'route': location(), 'screen': screen, 'state': snap};
    },
    'navigate': (p) async {
      final route = p['route'];
      if (route == null || !route.startsWith('/')) {
        return invalidParams('param route must start with /');
      }
      router.go(route);
      return {'route': location()};
    },
    'errors': (_) async {
      final records = errors.errors;
      errors.clear();
      return {
        'errors': [
          for (final r in records)
            {
              'time': r.time.toIso8601String(),
              'source': r.source,
              'error': r.error.toString(),
              'stackTrace': r.stackTrace?.toString(),
            },
        ],
      };
    },
  };
}

/// Runs [handler]; never throws, reports failures as `{error, message}`.
Future<DriveResult> runDriveHandler(
  DriveHandler handler,
  Map<String, String> params,
) async {
  try {
    return await handler(params);
  } on Object catch (e) {
    return {'error': 'internal', 'message': e.toString()};
  }
}

/// Registers every `ext.mitlio.*` extension. Call only under `kDebugMode`.
void registerDebugDrive(ProviderContainer container) {
  final handlers = {
    ...buildDriveHandlers(
      errors: container.read(errorSinkProvider),
      router: container.read(routerProvider),
      data: container.read(debugDataControlProvider),
      snapshots: buildSnapshotRegistry(container),
    ),
    ...groupsDriveHandlers(container),
    ...tripsDriveHandlers(container),
    ...expensesDriveHandlers(container),
    ...expenseHistoryDriveHandlers(container),
    ...balancesDriveHandlers(container),
    ...paymentDriveHandlers(container),
    ...settleDriveHandlers(container),
    ...setupDriveHandlers(container),
    ...personalDriveHandlers(container),
    ...myQrDriveHandlers(container),
    ...feedbackDriveHandlers(container),
    ...screenshotDriveHandlers(container),
    ...profilePhotoDriveHandlers(container),
    ...rareFlowsDriveHandlers(container),
    ...recurringDriveHandlers(container),
    ...ridesDriveHandlers(container),
    ...exportDriveHandlers(container),
    ...statisticsDriveHandlers(container),
    ...fuelDriveHandlers(container),
    ...syncDriveHandlers(container),
    ...shareDriveHandlers(container),
    ...connectionsDriveHandlers(container),
    ...joinDriveHandlers(container),
    ...authDriveHandlers(container),
    ...routeDriveHandlers(container),
    ...pushDriveHandlers(container),
    ...supportDriveHandlers(container),
  };
  for (final entry in handlers.entries) {
    developer.registerExtension('ext.mitlio.${entry.key}', (_, params) async {
      final result = await runDriveHandler(entry.value, params);
      return developer.ServiceExtensionResponse.result(jsonEncode(result));
    });
  }
}
