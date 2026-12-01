import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockHomeCubit extends Mock implements HomeCubit {}

void main() {
  const coreNotificationCases = [
    (code: 'coreFollowUp', expectedTab: HomeTab.servantClass),
    (code: 'coreLinkRequest', expectedTab: HomeTab.servantRequests),
    (code: 'coreEditRequest', expectedTab: HomeTab.servantRequests),
    (code: 'coreLevelUp', expectedTab: HomeTab.servantNotebook),
    (code: 'coreMedal', expectedTab: HomeTab.servantNotebook),
    (code: 'coreRuleChanged', expectedTab: HomeTab.servantNotebook),
    (code: 'coreNotification', expectedTab: HomeTab.servantAccount),
  ];

  group('CoreNotificationRouter', () {
    late _MockHomeCubit mockHomeCubit;

    setUp(() {
      mockHomeCubit = _MockHomeCubit();
      when(() => mockHomeCubit.isClosed).thenReturn(false);
      when(
        () => mockHomeCubit.changeMode(
          HomeMode.spiritualNotebook,
          HomeModeSwitchEntry.drawer,
        ),
      ).thenAnswer((_) async {});
      initGlobalProviderContainer([
        homeCubitProvider.overrideWithValue(mockHomeCubit),
      ]);
    });

    tearDown(resetGlobalProviderContainer);

    test(
      'returns false when notification additionalData is null',
      () {
        final notification = Notification(
          id: 'notif-null',
          title: 'Title',
          body: 'Body',
          sentTime: DateTime.utc(2026, 12, 1, 10),
          senderUID: 'sender-1',
        );

        final handled = CoreNotificationRouter.maybeHandle(notification);

        expect(handled, isFalse);
      },
    );

    test(
      'returns false when notification code does not start with core',
      () {
        final notification = Notification(
          id: 'notif-attendance',
          title: 'Title',
          body: 'Body',
          sentTime: DateTime.utc(2026, 12, 1, 10),
          senderUID: 'sender-1',
          additionalData: const {'code': 'attendance'},
        );

        final handled = CoreNotificationRouter.maybeHandle(notification);

        expect(handled, isFalse);
      },
    );

    for (final (:code, :expectedTab) in coreNotificationCases) {
      test(
        'switches to spiritual notebook mode and selects ${expectedTab.name} '
        'tab for $code',
        () async {
          final notification = Notification(
            id: 'notif-$code',
            title: 'Title',
            body: 'Body',
            sentTime: DateTime.utc(2026, 12, 1, 10),
            senderUID: 'sender-1',
            additionalData: {'code': code},
          );
          final expectedTabIndex = HomeMode.spiritualNotebook.tabs.indexOf(
            expectedTab,
          );

          final handled = CoreNotificationRouter.maybeHandle(notification);
          await pumpEventQueue();

          expect(handled, isTrue);
          verify(
            () => mockHomeCubit.changeMode(
              HomeMode.spiritualNotebook,
              HomeModeSwitchEntry.drawer,
            ),
          );
          verify(() => mockHomeCubit.selectTab(expectedTabIndex));
        },
      );
    }
  });
}
