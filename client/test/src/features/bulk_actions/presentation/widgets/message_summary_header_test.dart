import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../utils.dart';

void main() {
  const phone = PhoneContact(id: 'c1', phone: '01000000001');

  setUp(
    () => initGlobalProviderContainer([
      imageUrlCacheServiceProvider.overrideWithValue(
        MockImageUrlCacheService(),
      ),
    ]),
  );

  tearDown(defaultTearDown);

  Recipient recipient(String name, RecipientStatus status) => Recipient.of(
    Person(id: name, name: name, contacts: const [phone]),
  ).copyWith(status: status);

  Recipient recipientWithoutPhone(String name) =>
      Recipient.of(Person(id: name, name: name));

  Future<String?> pumpSubtitle(
    WidgetTester tester,
    List<Recipient> recipients,
  ) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: MessageSummaryHeader(
          state: MessageRunPassEnded(
            recipients: recipients,
            opensNextChatOnReturn: false,
          ),
        ),
      ),
    );

    return tester
        .widget<Text>(find.byKey(MessageSummaryHeaderKeys.subtitle))
        .textSpan
        ?.toPlainText();
  }

  testWidgets('a stopped pass counts everyone not sent against everyone', (
    tester,
  ) async {
    final subtitle = await pumpSubtitle(tester, [
      recipient('مارك', RecipientStatus.sent),
      recipient('مينا', RecipientStatus.pending),
      recipientWithoutPhone('بيتر'),
    ]);

    expect(subtitle, contains('${2.inArabicDigits} من ${3.inArabicDigits}'));
  });

  testWidgets('a finished pass counts everyone not sent against everyone', (
    tester,
  ) async {
    final subtitle = await pumpSubtitle(tester, [
      recipient('مارك', RecipientStatus.sent),
      recipientWithoutPhone('بيتر'),
    ]);

    expect(subtitle, contains('${1.inArabicDigits} من ${2.inArabicDigits}'));
  });

  testWidgets('a finished pass that reached everyone shows no count', (
    tester,
  ) async {
    final subtitle = await pumpSubtitle(tester, [
      recipient('مارك', RecipientStatus.sent),
      recipient('مينا', RecipientStatus.sent),
    ]);

    expect(subtitle, isNot(contains(0.inArabicDigits)));
  });
}
