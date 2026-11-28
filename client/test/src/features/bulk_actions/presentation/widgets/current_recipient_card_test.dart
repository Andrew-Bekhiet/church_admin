import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../utils.dart';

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
              onEditMessage: (_) {},
              onSelectPhone: (_) {},
            ),
          ),
        ),
      );

  testWidgets('an opened chat is marked on the card', (tester) async {
    await pumpCard(tester, CurrentChatState.open);

    expect(find.byKey(CurrentRecipientCardKeys.chatOpened), findsOneWidget);
  });

  testWidgets('a chat that failed to open is explained on the card', (
    tester,
  ) async {
    await pumpCard(tester, CurrentChatState.failedToOpen);

    expect(find.byKey(CurrentRecipientCardKeys.failedToOpen), findsOneWidget);
  });

  testWidgets('a person ready to message carries neither mark', (
    tester,
  ) async {
    await pumpCard(tester, CurrentChatState.unopened);

    expect(
      [
        find.byKey(CurrentRecipientCardKeys.chatOpened),
        find.byKey(CurrentRecipientCardKeys.failedToOpen),
      ].map((finder) => finder.evaluate().length),
      [0, 0],
    );
  });
}
