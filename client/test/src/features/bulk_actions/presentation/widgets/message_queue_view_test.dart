import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/mock_image_url_cache_service.dart';
import '../../../../material_ui_test_app.dart';
import '../../../../utils.dart';

void main() {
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

  MessageRunSending sendingTo(List<Person> persons) =>
      MessageRunComposing(
                recipients: [
                  for (final (index, person) in persons.indexed)
                    Recipient.of(
                      person.copyWith(
                        contacts: [
                          PhoneContact(
                            id: 'c$index',
                            phone: '0100000000$index',
                          ),
                        ],
                      ),
                    ),
                ],
                opensNextChatOnReturn: false,
              )
              .withMessagesFrom(SendMessageScreen.defaultTemplate)
              .firstRemainingOrPassEnded(
                isResumedPass: false,
              )
          as MessageRunSending;

  final othersInWords = <int, String>{
    1: 'وآخر',
    2: 'وآخران',
    3: 'و${3.inArabicDigits} آخرين',
    10: 'و${10.inArabicDigits} آخرين',
    11: 'و${11.inArabicDigits} آخر',
  };

  for (final MapEntry(key: othersCount, value: expectedOthers)
      in othersInWords.entries) {
    testWidgets(
      'the up-next line agrees in Arabic with an others count of $othersCount',
      (
        tester,
      ) async {
        final persons = [
          for (int index = 0; index < othersCount + 3; index++)
            Person(id: 'p$index', name: 'شخص ${index.inArabicDigits}'),
        ];
        final secondUpNext = persons[2];

        await tester.pumpWidget(
          MaterialUiTestApp.withThemeAndLocale(
            child: MessageQueueView(
              title: 'واتساب',
              channelIcon: const SizedBox.shrink(),
              state: sendingTo(persons),
              onStop: () {},
              onOpensNextChatOnReturnChanged: (_) {},
              onSelectPhone: (_) {},
              onEditMessage: (_) {},
              onOpenChat: () {},
              onSkip: () {},
              onConfirmSent: () {},
              onMarkNotSent: () {},
              onCancelNextChatCountdown: () {},
            ),
          ),
        );

        expect(
          tester
              .widget<Text>(find.byKey(MessageQueueViewKeys.upNext))
              .textSpan
              ?.toPlainText(),
          endsWith('${secondUpNext.name} $expectedOthers'),
        );
      },
    );
  }
}
