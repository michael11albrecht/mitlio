import 'dart:async';

import 'package:flutter/services.dart';

/// "The user just took a screenshot." The OS reports it after the fact and
/// never hands over the picture, so nothing here reads or stores an image.
abstract interface class ScreenshotEvents {
  /// One event per screenshot taken while the app is in the foreground.
  Stream<void> get events;
}

/// No detection (Linux harness, tests, Android before 14): never fires.
class UnavailableScreenshotEvents implements ScreenshotEvents {
  const UnavailableScreenshotEvents();

  @override
  Stream<void> get events => const Stream<void>.empty();
}

/// iOS `userDidTakeScreenshotNotification` and Android 14+
/// `Activity.ScreenCaptureCallback`, both forwarded over one event channel.
class ChannelScreenshotEvents implements ScreenshotEvents {
  ChannelScreenshotEvents({EventChannel? channel})
    : _channel = channel ?? const EventChannel('app.mitlio/screenshots');

  final EventChannel _channel;

  @override
  Stream<void> get events => _channel.receiveBroadcastStream().map((_) {});
}
