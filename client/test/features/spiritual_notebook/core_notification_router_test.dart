import 'dart:async';
import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../src/features/home/support/home_cubit_fixture.dart';
import '../../src/utils.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

void main() {
  group('CoreNotificationRouter', () {
    const firstClass = CoreCohort(
      id: 'cohort-class-1',
      ref: 'class-1',
      name: 'فصل أولى إعدادي',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    const secondClass = CoreCohort(
      id: 'cohort-class-2',
      ref: 'class-2',
      name: 'فصل تانية إعدادي',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    );
    const profileId = 'profile-1';
    const inboxItemId = 'inbox-item-1';

    late HomeCubit homeCubit;
    late MockCoreNotebookApi notebookApi;
    late MockCoreSupervisionApi supervisionApi;
    late SpiritualNotebookBootstrapCubit bootstrapCubit;

    final pushNotification = Notification(
      id: 'notification-1',
      title: 'Title',
      body: 'Body',
      sentTime: DateTime.utc(2026, 12, 1, 10),
      senderUID: 'sender-1',
    );

    setUp(() {
      notebookApi = MockCoreNotebookApi();
      supervisionApi = MockCoreSupervisionApi();
      when(() => notebookApi.getProfiles()).thenAnswer((_) async => const []);
      when(
        () => supervisionApi.getCohorts(),
      ).thenAnswer((_) async => const [firstClass, secondClass]);
      when(
        () => supervisionApi.getLinkRequests(any()),
      ).thenAnswer((_) async => const []);
      when(
        () => notebookApi.markInboxItemRead(
          profileId: any(named: 'profileId'),
          itemId: any(named: 'itemId'),
          opId: any(named: 'opId'),
        ),
      ).thenAnswer((_) async => InboxItem.fromJson(const {'id': inboxItemId}));

      homeCubit = HomeCubitFixture().buildCubit();
      bootstrapCubit = SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
        forbiddenResponses: const Stream.empty(),
        currentRole: () => const CoreUserRole(
          isPriest: false,
          churchWide: {CoreServantPermission.view},
          byCohortRef: {},
        ),
      );
      initGlobalProviderContainer([
        homeCubitProvider.overrideWithValue(homeCubit),
        spiritualNotebookBootstrapCubitProvider.overrideWithValue(
          bootstrapCubit,
        ),
      ]);
    });

    tearDown(() async {
      await homeCubit.close();
      await bootstrapCubit.close();
      defaultTearDown();
    });

    test('a push of Church Admin itself is left to the old dialog', () {
      final handled = CoreNotificationRouter.maybeOpenNotebookTabFor(
        pushNotification.copyWith(additionalData: const {'code': 'attendance'}),
      );

      expect(handled, isFalse);
      expect(homeCubit.state.mode, HomeMode.sundaySchool);
    });

    for (final code in CorePushCode.values) {
      test('${code.wire} opens ${code.tab.name} in the notebook', () async {
        CoreNotificationRouter.maybeOpenNotebookTabFor(
          pushNotification.copyWith(additionalData: {'code': code.wire}),
        );
        await pumpEventQueue();

        expect(homeCubit.state.mode, HomeMode.spiritualNotebook);
        expect(homeCubit.state.currentTab, code.tab);
      });
    }

    test(
      'a Core code this version does not know opens the notifications',
      () async {
        CoreNotificationRouter.maybeOpenNotebookTabFor(
          pushNotification.copyWith(
            additionalData: const {'code': 'coreSomethingNew'},
          ),
        );
        await pumpEventQueue();

        expect(homeCubit.state.currentTab, CorePushCode.notification.tab);
      },
    );

    test('a link request opens the requests of the class it names', () async {
      CoreNotificationRouter.maybeOpenNotebookTabFor(
        pushNotification.copyWith(
          additionalData: {
            'code': CorePushCode.linkRequest.wire,
            'params': jsonEncode({'cohort_id': secondClass.id}),
          },
        ),
      );
      await pumpEventQueue();

      expect(homeCubit.state.currentTab, HomeTab.servantRequests);
      expect(bootstrapCubit.state.selectedCohort, secondClass);
    });

    test('a link request in the shown class counts it on the badge', () async {
      await bootstrapCubit.load();
      when(
        () => supervisionApi.getLinkRequests(firstClass.id),
      ).thenAnswer(
        (_) async => [
          LinkRequest.fromJson(const {'id': 'lr-1'}),
        ],
      );

      CoreNotificationRouter.maybeOpenNotebookTabFor(
        pushNotification.copyWith(
          additionalData: {
            'code': CorePushCode.linkRequest.wire,
            'params': jsonEncode({'cohort_id': firstClass.id}),
          },
        ),
      );
      await pumpEventQueue();

      expect(bootstrapCubit.state.pendingRequestsCount, 1);
    });

    test(
      'opening a push of his own notebook marks its inbox item read',
      () async {
        CoreNotificationRouter.maybeOpenNotebookTabFor(
          pushNotification.copyWith(
            additionalData: {
              'code': CorePushCode.medal.wire,
              'params': jsonEncode({
                'profile_id': profileId,
                'inbox_item_id': inboxItemId,
              }),
            },
          ),
        );
        await pumpEventQueue();

        verify(
          () => notebookApi.markInboxItemRead(
            profileId: profileId,
            itemId: inboxItemId,
            opId: any(named: 'opId'),
          ),
        );
      },
    );
  });
}
