import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/bulk_actions/application/current_chat_state.dart';
import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/current_recipient_card.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/application/viewable_object_service.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../../material_ui_test_app.dart';
import '../../../../../utils.dart';

void main() {
  const phone = PhoneContact(id: 'c1', phone: '01000000001');
  final mina = Person(id: 'p1', name: 'مينا', contacts: const [phone]);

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

  Future<void> pumpCard(WidgetTester tester, CurrentChatState chatState) =>
      tester.pumpWidget(
        MaterialUiTestApp.withThemeAndLocale(
          child: SingleChildScrollView(
            child: CurrentRecipientCard(
              recipient: Recipient.of(mina),
              chatState: chatState,
              openFailedNotice: null,
              onEditMessage: (_) {},
              onSelectPhone: (_) {},
              onCancelNextChatCountdown: () {},
            ),
          ),
        ),
      );

  for (final chatState in CurrentChatState.values) {
    testWidgets(
      'the card marks the chat as opened only while it is open '
      '(${chatState.name})',
      (tester) async {
        await pumpCard(tester, chatState);

        expect(
          find.byKey(CurrentRecipientCardKeys.chatOpened).evaluate().length,
          chatState == CurrentChatState.open ? 1 : 0,
        );
      },
    );
  }
}
