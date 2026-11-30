import 'package:church_admin/church_admin.dart';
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
              openFailedTitle: 'تعذّر فتح واتساب',
              openFailedReason: 'قد يكون واتساب غير مثبّت على الجهاز.',
              sendInsteadLabel: null,
              sendInsteadIcon: null,
              onSendInstead: () {},
              onEditMessage: (_) {},
              onSelectPhone: (_) {},
              onCancelNextChatCountdown: () {},
            ),
          ),
        ),
      );

  for (final chatState in CurrentChatState.values) {
    testWidgets(
      'the card carries the marks for the chat state ${chatState.name}',
      (
        tester,
      ) async {
        await pumpCard(tester, chatState);

        expect(
          [
            find.byKey(CurrentRecipientCardKeys.chatOpened),
            find.byKey(CurrentRecipientCardKeys.failedToOpen),
          ].map((finder) => finder.evaluate().length),
          switch (chatState) {
            CurrentChatState.open => [1, 0],
            CurrentChatState.failedToOpen => [0, 1],
            CurrentChatState.unopened => [0, 0],
          },
        );
      },
    );
  }
}
