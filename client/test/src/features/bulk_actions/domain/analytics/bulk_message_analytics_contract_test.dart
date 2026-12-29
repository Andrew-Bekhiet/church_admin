import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/models/platform_value.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_channel.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/application/phone_number_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../fakes/mock_launcher_service.dart';
import '../../../../fakes/mock_sms_composer_api.dart';

void main() {
  group('bulk message analytics contract', () {
    const phone = PhoneContact(id: 'c1', phone: '01000000001');

    List<Recipient> recipientsWith(
      RecipientStatus status, {
      required int count,
      bool hasPhone = true,
    }) => List.generate(
      count,
      (index) => Recipient.of(
        Person(
          id: '${status.name}-$hasPhone-$index',
          name: 'شخص $index',
          contacts: hasPhone ? const [phone] : const [],
        ),
      ).copyWith(status: status),
    );

    final runFinish = BulkMessageRunFinish(
      channel: WhatsappMessageChannel(
        launcherService: MockLauncherService(),
        phoneNumberService: const PhoneNumberService(),
      ),
      run: MessageRunPassEnded(
        recipients: [
          ...recipientsWith(RecipientStatus.sent, count: 1),
          ...recipientsWith(RecipientStatus.notSent, count: 2),
          ...recipientsWith(RecipientStatus.openFailed, count: 3),
          ...recipientsWith(RecipientStatus.skipped, count: 4),
          ...recipientsWith(RecipientStatus.pending, count: 5),
          ...recipientsWith(RecipientStatus.pending, count: 6, hasPhone: false),
        ],
        opensNextChatOnReturn: true,
        canUseFallbackChannel: false,
      ),
      passCount: 2,
      smsPassCount: 1,
    );

    final contracts = <(AnalyticsEvent, String, Json)>[
      (
        runFinish,
        'bulk_message:run_finish',
        {
          'channel': 'whatsapp',
          'recipient_count': 21,
          'sent_count': 1,
          'sms_fallback_sent_count': 0,
          'not_sent_count': 2,
          'open_failed_count': 3,
          'skipped_count': 4,
          'remaining_count': 5,
          'without_phone_count': 6,
          'pass_count': 2,
          'sms_pass_count': 1,
          'opens_next_chat_on_return': true,
        },
      ),
    ];

    for (final (event, expectedName, expectedProperties) in contracts) {
      final sentKeys = expectedProperties.isEmpty
          ? 'no properties'
          : expectedProperties.keys.join(', ');

      test('$expectedName sends $sentKeys', () {
        expect(event.name, expectedName);
        expect(event.properties, expectedProperties);
      });
    }

    test('a run counts the people it reached by SMS instead', () {
      final reachedBySms = Recipient.of(
        Person(id: 'p1', name: 'مينا', contacts: const [phone]),
        status: RecipientStatus.sent,
        usesFallbackChannel: true,
      );
      final movedToSmsButNotOpened = Recipient.of(
        Person(id: 'p2', name: 'مارك', contacts: const [phone]),
        status: RecipientStatus.openFailed,
        usesFallbackChannel: true,
      );
      final runWithSmsFallback = BulkMessageRunFinish(
        channel: runFinish.channel,
        run: MessageRunPassEnded(
          recipients: [reachedBySms, movedToSmsButNotOpened],
          opensNextChatOnReturn: false,
          canUseFallbackChannel: true,
        ),
        passCount: 1,
        smsPassCount: 0,
      );

      expect(runWithSmsFallback.properties['sms_fallback_sent_count'], 1);
    });

    test('a run on the SMS channel reports its channel as sms', () {
      final smsRunFinish = BulkMessageRunFinish(
        channel: SmsMessageChannel(
          launcherService: MockLauncherService(),
          phoneNumberService: const PhoneNumberService(),
          smsComposerApi: MockSmsComposerApi(),
          platform: const CurrentPlatformService(PlatformValue.android),
        ),
        run: runFinish.run,
        passCount: runFinish.passCount,
        smsPassCount: runFinish.smsPassCount,
      );

      expect(smsRunFinish.properties['channel'], 'sms');
    });
  });
}
