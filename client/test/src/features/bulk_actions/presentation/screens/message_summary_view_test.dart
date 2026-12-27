import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_cubit.dart';
import 'package:church_admin/src/features/bulk_actions/application/message_run_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_channel_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/message_run_labels.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/screens/message_summary_view.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/shared/recipient_status_bar.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/summary/message_summary_group.dart';
import 'package:church_admin/src/features/bulk_actions/utils/recipient_status_color.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/application/viewable_object_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../shown_texts.dart';
import '../../../../utils.dart';

void main() {
  const phone = PhoneContact(id: 'c1', phone: '01000000001');

  setUp(
    () => initGlobalProviderContainer([
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
      viewableObjectServiceProvider.overrideWith(
        (_) => ViewableObjectService(
          router: KaiselRouter<AppRoute>(initial: const HomeScreenRoute()),
        ),
      ),
    ]),
  );

  tearDown(defaultTearDown);

  Recipient recipient(String name, RecipientStatus status) => Recipient.of(
    Person(id: name, name: name, contacts: const [phone]),
    status: status,
  );

  const whatsappLabels = MessageRunLabels(
    main: WhatsappChannelLabels(),
    fallback: null,
  );
  const whatsappWithSmsLabels = MessageRunLabels(
    main: WhatsappChannelLabels(),
    fallback: SmsChannelLabels(),
  );

  Recipient recipientWithoutPhone(String name) =>
      Recipient.of(Person(id: name, name: name));

  Future<void> pumpSummary(
    WidgetTester tester,
    List<Recipient> recipients, {
    required MessageRunLabels labels,
    required bool canUseFallbackChannel,
  }) async {
    tester.view
      ..physicalSize = const Size(720, 2400)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: BlocProvider<MessageRunCubit>(
          create: (_) => _MockMessageRunCubit(),
          child: MessageSummaryView(
            labels: labels,
            state: MessageRunPassEnded(
              recipients: recipients,
              opensNextChatOnReturn: false,
              canUseFallbackChannel: canUseFallbackChannel,
            ),
          ),
        ),
      ),
    );
  }

  String? countOf(WidgetTester tester, Key titleKey) => tester
      .widget<Text>(find.byKey(MessageSummaryGroupKeys.countFor(titleKey)))
      .data;

  testWidgets('the groups that need action come first, the sent ones last', (
    tester,
  ) async {
    await pumpSummary(
      tester,
      [
        recipient('مارك', RecipientStatus.sent),
        recipientWithoutPhone('بيتر'),
        recipient('مينا', RecipientStatus.pending),
        recipient('يوحنا', RecipientStatus.skipped),
        recipient('بولس', RecipientStatus.notSent),
      ],
      labels: whatsappLabels,
      canUseFallbackChannel: false,
    );

    final titleTops = [
      MessageSummaryViewKeys.notSentOrOpenFailedTitle,
      MessageSummaryViewKeys.skippedTitle,
      MessageSummaryViewKeys.remainingTitle,
      MessageSummaryViewKeys.withoutPhoneTitle,
      MessageSummaryViewKeys.sentTitle,
    ].map((key) => tester.getTopLeft(find.byKey(key)).dy).toList();

    expect(titleTops, [...titleTops]..sort());
  });

  Color? segmentColorAt(WidgetTester tester, int index) =>
      (tester
                  .widget<Container>(
                    find.byKey(RecipientStatusBarKeys.segmentFor(index)),
                  )
                  .decoration
              as ShapeDecoration?)
          ?.color;

  testWidgets('the status bar lists people in the order of the groups', (
    tester,
  ) async {
    await pumpSummary(
      tester,
      [
        recipient('مارك', RecipientStatus.sent),
        recipient('مينا', RecipientStatus.pending),
        recipient('يوحنا', RecipientStatus.skipped),
        recipient('بولس', RecipientStatus.notSent),
      ],
      labels: whatsappLabels,
      canUseFallbackChannel: false,
    );
    final colorScheme = ColorScheme.of(
      tester.element(find.byType(MessageSummaryView)),
    );

    expect(
      [for (int index = 0; index < 4; index++) segmentColorAt(tester, index)],
      [
        RecipientStatus.notSent.colorIn(colorScheme),
        RecipientStatus.skipped.colorIn(colorScheme),
        RecipientStatus.pending.colorIn(colorScheme),
        RecipientStatus.sent.colorIn(colorScheme),
      ],
    );
  });

  testWidgets('the status bar leaves out people without a phone', (
    tester,
  ) async {
    await pumpSummary(
      tester,
      [
        recipient('مارك', RecipientStatus.sent),
        Recipient.of(
          Person(id: 'بيتر', name: 'بيتر'),
          status: RecipientStatus.sent,
        ),
        recipientWithoutPhone('مينا'),
      ],
      labels: whatsappLabels,
      canUseFallbackChannel: false,
    );

    expect(
      [
        RecipientStatusBarKeys.segmentFor(0),
        RecipientStatusBarKeys.segmentFor(1),
      ].map((key) => find.byKey(key).evaluate().length),
      [1, 0],
    );
  });

  testWidgets('each group shows how many people it holds', (tester) async {
    await pumpSummary(
      tester,
      [
        recipient('مارك', RecipientStatus.notSent),
        recipient('مينا', RecipientStatus.openFailed),
        recipient('يوحنا', RecipientStatus.skipped),
        recipient('بولس', RecipientStatus.skipped),
        recipient('بطرس', RecipientStatus.skipped),
      ],
      labels: whatsappLabels,
      canUseFallbackChannel: false,
    );

    expect(
      [
        countOf(tester, MessageSummaryViewKeys.notSentOrOpenFailedTitle),
        countOf(tester, MessageSummaryViewKeys.skippedTitle),
      ],
      [2.inArabicDigits, 3.inArabicDigits],
    );
  });

  testWidgets('a group with nobody in it is not shown', (tester) async {
    await pumpSummary(
      tester,
      [
        recipient('مارك', RecipientStatus.sent),
      ],
      labels: whatsappLabels,
      canUseFallbackChannel: false,
    );

    expect(find.byKey(MessageSummaryViewKeys.skippedTitle), findsNothing);
  });

  testWidgets('only a sent person reached by SMS is marked so', (
    tester,
  ) async {
    final reachedBySms = recipient(
      'مينا',
      RecipientStatus.sent,
    ).copyWith(usesFallbackChannel: true);
    final reachedByWhatsapp = recipient('مارك', RecipientStatus.sent);
    await pumpSummary(
      tester,
      [reachedBySms, reachedByWhatsapp],
      labels: whatsappWithSmsLabels,
      canUseFallbackChannel: true,
    );
    await tester.tap(
      find.byKey(
        MessageSummaryGroupKeys.foldToggleFor(MessageSummaryViewKeys.sentTitle),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      [reachedBySms, reachedByWhatsapp].map(
        (recipient) => find
            .byKey(
              MessageSummaryViewKeys.reachedByFallbackFor(recipient.person),
            )
            .evaluate()
            .length,
      ),
      [1, 0],
    );
  });

  testWidgets('the SMS offer counts only those not sent or not opened', (
    tester,
  ) async {
    await pumpSummary(
      tester,
      [
        recipient('مينا', RecipientStatus.notSent),
        recipient('مارك', RecipientStatus.openFailed),
        recipient('بيتر', RecipientStatus.skipped),
        recipient('بولا', RecipientStatus.sent),
      ],
      labels: whatsappWithSmsLabels,
      canUseFallbackChannel: true,
    );

    expect(
      tester.textIn(find.byKey(MessageSummaryViewKeys.retryOnFallbackButton)),
      const SmsChannelLabels().retryLabel(2),
    );
  });

  testWidgets('only a person whose app could not be opened says so', (
    tester,
  ) async {
    final openFailed = recipient('مارك', RecipientStatus.openFailed);
    final notSent = recipient('مينا', RecipientStatus.notSent);
    await pumpSummary(
      tester,
      [openFailed, notSent],
      labels: whatsappLabels,
      canUseFallbackChannel: false,
    );

    expect(
      [openFailed, notSent].map(
        (recipient) => find
            .byKey(MessageSummaryViewKeys.openFailedFor(recipient.person))
            .evaluate()
            .length,
      ),
      [1, 0],
    );
  });

  testWidgets('after a finished pass the sent people stay folded until '
      'unfolded', (tester) async {
    final sent = recipient('مارك', RecipientStatus.sent);
    await pumpSummary(
      tester,
      [
        sent,
        recipient('مينا', RecipientStatus.skipped),
      ],
      labels: whatsappLabels,
      canUseFallbackChannel: false,
    );

    final sentRow = find.byKey(MessageSummaryViewKeys.sentFor(sent.person));
    final rowsWhileFolded = sentRow.evaluate().length;
    await tester.tap(
      find.byKey(
        MessageSummaryGroupKeys.foldToggleFor(MessageSummaryViewKeys.sentTitle),
      ),
    );
    await tester.pumpAndSettle();

    expect([rowsWhileFolded, sentRow.evaluate().length], [0, 1]);
  });

  testWidgets('a folded sent group opens once someone is left to resume', (
    tester,
  ) async {
    final sent = recipient('مارك', RecipientStatus.sent);
    final mina = recipient('مينا', RecipientStatus.skipped);
    await pumpSummary(
      tester,
      [sent, mina],
      labels: whatsappLabels,
      canUseFallbackChannel: false,
    );
    final sentRow = find.byKey(MessageSummaryViewKeys.sentFor(sent.person));
    final rowsWhileFolded = sentRow.evaluate().length;

    await pumpSummary(
      tester,
      [
        sent,
        mina.copyWith(status: RecipientStatus.pending),
      ],
      labels: whatsappLabels,
      canUseFallbackChannel: false,
    );

    expect([rowsWhileFolded, sentRow.evaluate().length], [0, 1]);
  });

  testWidgets('an unfolded sent group stays open after scrolling away and '
      'back', (tester) async {
    final sent = recipient('مارك', RecipientStatus.sent);
    await pumpSummary(
      tester,
      [
        sent,
        for (int index = 0; index < 40; index++)
          recipient('مخدوم ${index.inArabicDigits}', RecipientStatus.skipped),
      ],
      labels: whatsappLabels,
      canUseFallbackChannel: false,
    );
    final foldToggle = find.byKey(
      MessageSummaryGroupKeys.foldToggleFor(MessageSummaryViewKeys.sentTitle),
    );
    await tester.scrollUntilVisible(foldToggle, 500);
    await tester.tap(foldToggle);
    await tester.pumpAndSettle();

    await tester.drag(find.byType(Scrollable), const Offset(0, 10000));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Scrollable), const Offset(0, -10000));
    await tester.pumpAndSettle();

    expect(
      find.byKey(MessageSummaryViewKeys.sentFor(sent.person)),
      findsOneWidget,
    );
  });

  testWidgets('after a stopped pass the sent people are listed', (
    tester,
  ) async {
    final sent = recipient('مارك', RecipientStatus.sent);
    await pumpSummary(
      tester,
      [
        sent,
        recipient('مينا', RecipientStatus.pending),
      ],
      labels: whatsappLabels,
      canUseFallbackChannel: false,
    );

    expect(
      find.byKey(MessageSummaryViewKeys.sentFor(sent.person)),
      findsOneWidget,
    );
  });
}

class _MockMessageRunCubit extends MockCubit<MessageRunState>
    implements MessageRunCubit {}
