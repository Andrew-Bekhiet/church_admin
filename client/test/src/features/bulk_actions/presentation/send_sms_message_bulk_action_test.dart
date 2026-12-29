import 'package:church_admin/src/core/models/platform_value.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/services/phone_number_service.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/send_sms_message_bulk_action.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/mock_launcher_service.dart';
import '../../../fakes/mock_sms_composer_api.dart';

void main() {
  final person = Person(id: 'p1', name: 'مينا');

  SendSmsMessageBulkAction actionOn(PlatformValue platform) =>
      SendSmsMessageBulkAction(
        launcherService: MockLauncherService(),
        phoneNumberService: const PhoneNumberService(),
        smsComposerApi: MockSmsComposerApi(),
        platform: CurrentPlatformService(platform),
      );

  bool isOfferedOn(PlatformValue platform) =>
      actionOn(platform).isApplicableToAnyOf([person]);

  test('the SMS action is offered for persons on Android', () {
    expect(isOfferedOn(PlatformValue.android), isTrue);
  });

  test('the SMS action is offered for persons on iOS', () {
    expect(isOfferedOn(PlatformValue.ios), isTrue);
  });

  test('the SMS action is not offered on the web', () {
    expect(isOfferedOn(PlatformValue.web), isFalse);
  });

  test('the SMS action is not offered on a desktop', () {
    expect(isOfferedOn(PlatformValue.macos), isFalse);
  });

  test('the SMS action is not offered for a selection without persons', () {
    const family = Family(id: 'f1', name: 'عائلة');

    final isOffered = actionOn(
      PlatformValue.android,
    ).isApplicableToAnyOf([family]);

    expect(isOffered, isFalse);
  });
}
