import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/src/core/services/sms_composer_api.g.dart',
    swiftOut: 'ios/Runner/SmsComposerApi.g.swift',
  ),
)
@HostApi()
abstract class SmsComposerApi {
  @async
  SmsComposeResult composeSms(String phone, String message);

  @async
  bool canSendSms();
}

enum SmsComposeResult { sent, cancelled, failed }
