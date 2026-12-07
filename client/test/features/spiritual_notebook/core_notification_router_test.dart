import 'dart:async';
import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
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
    const ownProfile = CoreProfile(
      id: 'profile-1',
      displayName: 'خادم تجريبي',
      role: CoreProfileRole.self,
      features: {CoreFeature.notebook},
      pinProtected: false,
    );
    const otherProfileId = 'profile-of-previous-user';
    const inboxItemId = 'inbox-item-1';

    late HomeCubit homeCubit;
    late MockCoreNotebookApi notebookApi;
    late MockCoreSupervisionApi supervisionApi;
    late SpiritualNotebookBootstrapCubit bootstrapCubit;
    late KaiselRouter<AppRoute> appRouter;
    late CoreNotificationRouter notificationRouter;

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
      when(
        () => notebookApi.getProfiles(),
      ).thenAnswer((_) async => const [ownProfile]);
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
      appRouter = KaiselRouter<AppRoute>(initial: const HomeScreenRoute());
      notificationRouter = CoreNotificationRouter(
        homeCubit: homeCubit,
        bootstrapCubit: bootstrapCubit,
        appRouter: appRouter,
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

    test('a Core push opens the notebook mode', () async {
      await notificationRouter.open(
        const CorePush(code: CorePushCode.followUp),
      );

      expect(homeCubit.state.mode, HomeMode.spiritualNotebook);
    });

    // church-admin.md §B11, "The app opens".
    for (final (code, tab) in const [
      ('coreFollowUp', HomeTab.servantClass),
      ('coreLinkRequest', HomeTab.servantRequests),
      ('coreEditRequest', HomeTab.servantRequests),
      ('coreLevelUp', HomeTab.servantNotebook),
      ('coreMedal', HomeTab.servantNotebook),
      ('coreRuleChanged', HomeTab.servantNotebook),
      ('coreNotification', HomeTab.servantAccount),
      ('coreSomethingNew', HomeTab.servantAccount),
    ]) {
      test('$code opens the ${tab.name} tab', () async {
        await notificationRouter.open(
          CorePush.tryParse({'code': code}) ?? const CorePush(),
        );

        expect(homeCubit.state.currentTab, tab);
      });
    }

    test('a medal push opens his own medals', () async {
      await notificationRouter.open(
        CorePush(code: CorePushCode.medal, profileId: ownProfile.id),
      );

      expect(
        appRouter.stack.last,
        ServantOwnMedalsRoute(
          profileId: ownProfile.id,
          firstName: ownProfile.displayName,
        ),
      );
    });

    test('a rule-changed push opens his own rule', () async {
      await notificationRouter.open(
        CorePush(code: CorePushCode.ruleChanged, profileId: ownProfile.id),
      );

      expect(
        appRouter.stack.last,
        ServantOwnRuleRoute(
          profileId: ownProfile.id,
          displayName: ownProfile.displayName,
        ),
      );
    });

    test('a push for the previous account opens nothing of his', () async {
      await notificationRouter.open(
        const CorePush(
          code: CorePushCode.medal,
          profileId: otherProfileId,
          inboxItemId: inboxItemId,
        ),
      );
      await pumpEventQueue();

      expect(appRouter.stack, [const HomeScreenRoute()]);
      verifyNever(
        () => notebookApi.markInboxItemRead(
          profileId: any(named: 'profileId'),
          itemId: any(named: 'itemId'),
          opId: any(named: 'opId'),
        ),
      );
    });

    test('a link request opens the requests of the class it names', () async {
      await notificationRouter.open(
        CorePush.tryParse({
              'code': CorePushCode.linkRequest.wire,
              'params': jsonEncode({'cohort_id': secondClass.id}),
            }) ??
            const CorePush(),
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

      await notificationRouter.open(
        CorePush.tryParse({
              'code': CorePushCode.linkRequest.wire,
              'params': jsonEncode({'cohort_id': firstClass.id}),
            }) ??
            const CorePush(),
      );
      await pumpEventQueue();

      expect(bootstrapCubit.state.pendingRequestsCount, 1);
    });

    test(
      'opening a push of his own notebook marks its inbox item read',
      () async {
        await notificationRouter.open(
          CorePush.tryParse({
                'code': CorePushCode.medal.wire,
                'params': jsonEncode({
                  'profile_id': ownProfile.id,
                  'inbox_item_id': inboxItemId,
                }),
              }) ??
              const CorePush(),
        );
        await pumpEventQueue();

        verify(
          () => notebookApi.markInboxItemRead(
            profileId: ownProfile.id,
            itemId: inboxItemId,
            opId: any(named: 'opId'),
          ),
        );
      },
    );
  });
}
