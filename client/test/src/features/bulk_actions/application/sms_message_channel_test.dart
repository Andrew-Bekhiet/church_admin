import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/mock_launcher_service.dart';
import '../../../fakes/mock_sms_composer_api.dart';

void main() {
  const phoneNumbers = PhoneNumberService();
  const contact = PhoneContact(id: 'c1', phone: '01000000001');
  const message = 'كل سنة وانت طيب يا مينا';
  final formattedPhone = phoneNumbers.formatInternational(contact.phone);

  late MockLauncherService launcher;
  late MockSmsComposerApi composer;

  setUp(() {
    launcher = MockLauncherService();
    composer = MockSmsComposerApi();
  });

  SmsMessageChannel channelOn(PlatformValue platform) => SmsMessageChannel(
    launcherService: launcher,
    phoneNumberService: phoneNumbers,
    smsComposerApi: composer,
    platform: CurrentPlatformService(platform),
  );

  void stubSmsLaunch({required bool isLaunched}) => when(
    () => launcher.launchSMSChat(any(), text: any(named: 'text')),
  ).thenAnswer((_) async => isLaunched);

  void stubCompose(SmsComposeResult result) => when(
    () => composer.composeSms(any(), any()),
  ).thenAnswer((_) async => result);

  group('on Android', () {
    test(
      'opens the messages app on the number with the message filled in',
      () async {
        stubSmsLaunch(isLaunched: true);

        await channelOn(PlatformValue.android).openChat(contact, message);

        verify(() => launcher.launchSMSChat(formattedPhone, text: message));
      },
    );

    test(
      'leaves the send to the servant to confirm once the app opens',
      () async {
        stubSmsLaunch(isLaunched: true);

        final result = await channelOn(
          PlatformValue.android,
        ).openChat(contact, message);

        expect(result, ChatOutcome.opened);
      },
    );

    test('fails to open when no messages app opens', () async {
      stubSmsLaunch(isLaunched: false);

      final result = await channelOn(
        PlatformValue.android,
      ).openChat(contact, message);

      expect(result, ChatOutcome.failedToOpen);
    });
  });

  group('on iOS', () {
    test('composes the message to the number in the system sheet', () async {
      stubCompose(SmsComposeResult.sent);

      await channelOn(PlatformValue.ios).openChat(contact, message);

      verify(() => composer.composeSms(formattedPhone, message));
    });

    test('counts a message the servant sent as sent', () async {
      stubCompose(SmsComposeResult.sent);

      final result = await channelOn(
        PlatformValue.ios,
      ).openChat(contact, message);

      expect(result, ChatOutcome.sent);
    });

    test('counts a cancelled message as not sent', () async {
      stubCompose(SmsComposeResult.cancelled);

      final result = await channelOn(
        PlatformValue.ios,
      ).openChat(contact, message);

      expect(result, ChatOutcome.notSent);
    });

    test('counts a message that failed to send as not sent', () async {
      stubCompose(SmsComposeResult.failed);

      final result = await channelOn(
        PlatformValue.ios,
      ).openChat(contact, message);

      expect(result, ChatOutcome.notSent);
    });
  });

  group('availability', () {
    test('is available on Android without asking the system sheet', () async {
      final isAvailable = await channelOn(PlatformValue.android).isAvailable();

      expect(isAvailable, isTrue);
      verifyNever(() => composer.canSendSms());
    });

    test('is available on iOS when the device can send texts', () async {
      when(() => composer.canSendSms()).thenAnswer((_) async => true);

      final isAvailable = await channelOn(PlatformValue.ios).isAvailable();

      expect(isAvailable, isTrue);
    });

    test('is unavailable on iOS when the device cannot send texts', () async {
      when(() => composer.canSendSms()).thenAnswer((_) async => false);

      final isAvailable = await channelOn(PlatformValue.ios).isAvailable();

      expect(isAvailable, isFalse);
    });

    test('is unavailable on the web', () async {
      final isAvailable = await channelOn(PlatformValue.web).isAvailable();

      expect(isAvailable, isFalse);
    });
  });
}
