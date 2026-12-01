import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockHomeCubit extends Mock implements HomeCubit {}

void main() {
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

    test(
      'switches to spiritual notebook mode and selects servantClass tab for coreFollowUp',
      () async {
        final notification = Notification(
          id: 'notif-follow-up',
          title: 'Title',
          body: 'Body',
          sentTime: DateTime.utc(2026, 12, 1, 10),
          senderUID: 'sender-1',
          additionalData: const {'code': 'coreFollowUp'},
        );
        final expectedTabIndex = HomeMode.spiritualNotebook.tabs.indexOf(
          HomeTab.servantClass,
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

    test(
      'switches to spiritual notebook mode and selects servantRequests tab for coreLinkRequest',
      () async {
        final notification = Notification(
          id: 'notif-link-request',
          title: 'Title',
          body: 'Body',
          sentTime: DateTime.utc(2026, 12, 1, 10),
          senderUID: 'sender-1',
          additionalData: const {'code': 'coreLinkRequest'},
        );
        final expectedTabIndex = HomeMode.spiritualNotebook.tabs.indexOf(
          HomeTab.servantRequests,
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

    test(
      'switches to spiritual notebook mode and selects servantNotebook tab for coreLevelUp',
      () async {
        final notification = Notification(
          id: 'notif-level-up',
          title: 'Title',
          body: 'Body',
          sentTime: DateTime.utc(2026, 12, 1, 10),
          senderUID: 'sender-1',
          additionalData: const {'code': 'coreLevelUp'},
        );
        final expectedTabIndex = HomeMode.spiritualNotebook.tabs.indexOf(
          HomeTab.servantNotebook,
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
  });
}
