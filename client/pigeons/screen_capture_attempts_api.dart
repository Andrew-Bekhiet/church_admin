import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/core/services/screen_capture_attempts_api.g.dart',
    swiftOut: 'ios/Runner/ScreenCaptureAttemptsApi.g.swift',
    swiftOptions: SwiftOptions(includeErrorClass: false),
  ),
)
@EventChannelApi()
abstract class ScreenCaptureAttemptsApi {
  String screenCaptureAttempts();
}
