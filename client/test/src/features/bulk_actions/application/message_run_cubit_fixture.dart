import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/models/platform_value.dart';
import 'package:church_admin/src/core/repos/sync_kv_store.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/services/phone_number_service.dart';
import 'package:church_admin/src/core/services/sms_composer_api.g.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_channel.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/message_templates/domain/models/message_template.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/settings/application/user_preferences_service.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_box.dart';
import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/fake_persons_dao.dart';
import '../../../fakes/mock_auth_bloc.dart';
import '../../../fakes/mock_database_service.dart';
import '../../../fakes/mock_launcher_service.dart';
import '../../../fakes/mock_sms_composer_api.dart';
import '../../../fakes/recording_analytics_provider.dart';

class MessageRunCubitFixture {
  static const PhoneNumberService phoneNumbers = PhoneNumberService();
  static const PhoneContact minaPhone = PhoneContact(
    id: 'c1',
    phone: '01000000001',
    isMainPhone: true,
  );
  static const PhoneContact minaOtherPhone = PhoneContact(
    id: 'c2',
    phone: '01000000002',
  );
  static const PhoneContact markPhone = PhoneContact(
    id: 'c3',
    phone: '01000000003',
  );
  static const PhoneContact peterPhone = PhoneContact(
    id: 'c4',
    phone: '01000000004',
  );

  static final Person mina = Person(id: 'p1', name: 'مينا');
  static final Person mark = Person(id: 'p2', name: 'مارك');
  static final Person peter = Person(id: 'p3', name: 'بيتر');

  final MessageTemplate template = MessageTemplate(
    text: 'كل سنة وانت طيب يا {name}',
    fields: [PersonFields().name],
  );
  final FakePersonsDAO personsDAO = FakePersonsDAO();
  final MockLauncherService launcher = MockLauncherService();
  final MockSmsComposerApi smsComposer = MockSmsComposerApi();
  final RecordingAnalyticsProvider analytics = RecordingAnalyticsProvider();
  final FakeLoggingService logging = FakeLoggingService();
  final UserPreferencesService userPreferences;

  MessageRunCubitFixture({SyncKVStore? preferencesBox})
    : userPreferences = UserPreferencesService(
        box: preferencesBox ?? FakeSyncKVStore(),
        databaseService: MockDatabaseService(),
        authBloc: MockAuthBloc(),
        loggingService: LoggingService.I,
      ) {
    stubWhatsappLaunch(() async => true);
  }

  static MessageRunSending sendingStateOf(MessageRunCubit cubit) =>
      cubit.state as MessageRunSending;

  Recipient recipientOf(Person person, List<PhoneContact> contacts) =>
      Recipient.of(person.copyWith(contacts: contacts));

  void stubWhatsappLaunch(Future<bool> Function() launch) => when(
    () => launcher.launchWhatsappChat(any(), text: any(named: 'text')),
  ).thenAnswer((_) => launch());

  void stubWhatsappLaunchThrowing(Object error) => when(
    () => launcher.launchWhatsappChat(any(), text: any(named: 'text')),
  ).thenThrow(error);

  Completer<bool> holdWhatsappLaunches() {
    final gate = Completer<bool>();
    stubWhatsappLaunch(() => gate.future);

    return gate;
  }

  SmsMessageChannel get iosSmsChannel => SmsMessageChannel(
    launcherService: launcher,
    phoneNumberService: phoneNumbers,
    smsComposerApi: smsComposer,
    platform: const CurrentPlatformService(PlatformValue.ios),
  );

  SmsMessageChannel get androidSmsChannel => SmsMessageChannel(
    launcherService: launcher,
    phoneNumberService: phoneNumbers,
    smsComposerApi: smsComposer,
    platform: const CurrentPlatformService(PlatformValue.android),
  );

  void stubSmsLaunch({required bool isLaunched}) => when(
    () => launcher.launchSMSChat(any(), text: any(named: 'text')),
  ).thenAnswer((_) async => isLaunched);

  void stubSmsCompose(SmsComposeResult result) => when(
    () => smsComposer.composeSms(any(), any()),
  ).thenAnswer((_) async => result);

  MessageRunCubit buildCubit({
    Set<Person> persons = const {},
    MessageChannel? channel,
    MessageChannel? fallbackChannel,
  }) => MessageRunCubit(
    persons: persons,
    personsDAO: personsDAO,
    channel:
        channel ??
        WhatsappMessageChannel(
          launcherService: launcher,
          phoneNumberService: phoneNumbers,
        ),
    fallbackChannel: fallbackChannel,
    analyticsService: AnalyticsService([analytics], FakeLoggingService()),
    loggingService: logging,
    userPreferencesService: userPreferences,
  );

  MessageRunSending sendingTemplateTo({
    required List<Recipient> recipients,
    int currentIndex = 0,
    bool opensNextChatOnReturn = false,
    bool canUseFallbackChannel = false,
  }) =>
      (MessageRunComposing(
                    recipients: recipients,
                    opensNextChatOnReturn: opensNextChatOnReturn,
                    canUseFallbackChannel: canUseFallbackChannel,
                  )
                  .withMessagesFrom(template)
                  .firstRemainingOrPassEnded(isResumedPass: false)
              as MessageRunSending)
          .copyWith(currentIndex: currentIndex);

  Future<bool> launchingChatWith(Person person, PhoneContact contact) =>
      launcher.launchWhatsappChat(
        phoneNumbers.formatInternational(contact.phone),
        text: template.renderFor(person),
      );

  void verifyOnlyChatsOpenedInOrder(List<(Person, PhoneContact)> chats) {
    verifyInOrder([
      for (final (person, contact) in chats)
        () => launchingChatWith(person, contact),
    ]);
    verifyNoMoreInteractions(launcher);
  }
}
