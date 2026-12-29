import 'dart:async';
import 'dart:convert';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_push.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_push_code.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/navigation/core_notification_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../utils.dart';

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
        () => supervisionApi.getEditRequests(any()),
      ).thenAnswer((_) async => const []);
      when(
        () => notebookApi.markInboxItemRead(
          profileId: any(named: 'profileId'),
          itemId: any(named: 'itemId'),
          opId: any(named: 'opId'),
        ),
      ).thenAnswer((_) async => InboxItem.fromJson(const {'id': inboxItemId}));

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
        bootstrapCubit: bootstrapCubit,
        appRouter: appRouter,
        featureFlags: FakeFeatureFlagsRepo(),
      );
      initGlobalProviderContainer([
        spiritualNotebookBootstrapCubitProvider.overrideWithValue(
          bootstrapCubit,
        ),
        featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      ]);
    });

    tearDown(() async {
      await bootstrapCubit.close();
      defaultTearDown();
    });

    test('a push of Church Admin itself is left to the old dialog', () {
      final handled = CoreNotificationRouter.maybeOpenFor(
        pushNotification.copyWith(additionalData: const {'code': 'attendance'}),
      );

      expect(handled, isFalse);
    });

    test('a Core push is left to the old dialog while no screen shows it', () {
      final handled = CoreNotificationRouter.maybeOpenFor(
        pushNotification.copyWith(
          additionalData: const {'code': 'coreSomethingNew'},
        ),
      );

      expect(handled, isFalse);
    });

    test(
      'a follow-up push is left to the old dialog while follow-up is off',
      () {
        final handled = CoreNotificationRouter.maybeOpenFor(
          pushNotification.copyWith(
            additionalData: {'code': CorePushCode.followUp.wire},
          ),
        );

        expect(handled, isFalse);
      },
    );

    for (final code in [CorePushCode.levelUp, CorePushCode.notification]) {
      test('a ${code.wire} push opens his notebook', () async {
        await notificationRouter.open(
          CorePush(code: code, profileId: ownProfile.id),
        );

        expect(appRouter.stack.last, const ServantNotebookRoute());
      });
    }

    test('a medal push opens his own medals', () async {
      await notificationRouter.open(
        CorePush(code: CorePushCode.medal, profileId: ownProfile.id),
      );

      expect(
        appRouter.stack.last,
        ServantOwnMedalsRoute(profileId: ownProfile.id),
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

    test(
      'a push of his own notebook leaves the selected class as it was',
      () async {
        await notificationRouter.open(
          CorePush.tryParse({
                'code': CorePushCode.medal.wire,
                'params': jsonEncode({
                  'profile_id': ownProfile.id,
                  'cohort_id': secondClass.id,
                }),
              }) ??
              const CorePush(),
        );
        await pumpEventQueue();

        expect(bootstrapCubit.state.selectedCohort, firstClass);
      },
    );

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

    test('a follow-up push opens «فصلي» on the class it names while '
        'follow-up is on', () async {
      final followUpRouter = CoreNotificationRouter(
        bootstrapCubit: bootstrapCubit,
        appRouter: appRouter,
        featureFlags: FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
        ),
      );

      await followUpRouter.open(
        CorePush.tryParse({
              'code': CorePushCode.followUp.wire,
              'params': jsonEncode({'cohort_id': secondClass.id}),
            }) ??
            const CorePush(),
      );
      await pumpEventQueue();

      expect(bootstrapCubit.state.selectedCohort, secondClass);
      expect(appRouter.stack.last, const ServantClassRoute());
    });

    test('a second follow-up push does not open «فصلي» twice', () async {
      final followUpRouter = CoreNotificationRouter(
        bootstrapCubit: bootstrapCubit,
        appRouter: appRouter,
        featureFlags: FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
        ),
      );
      final push =
          CorePush.tryParse({'code': CorePushCode.followUp.wire}) ??
          const CorePush();

      await followUpRouter.open(push);
      await followUpRouter.open(push);

      expect(appRouter.stack, const [HomeScreenRoute(), ServantClassRoute()]);
    });

    test('a follow-up push is ignored while follow-up is off: nothing is '
        'read and nothing opens', () async {
      await notificationRouter.open(
        CorePush.tryParse({
              'code': CorePushCode.followUp.wire,
              'params': jsonEncode({'cohort_id': secondClass.id}),
            }) ??
            const CorePush(),
      );
      await pumpEventQueue();

      expect(bootstrapCubit.state, const SpiritualNotebookBootstrapInitial());
      expect(appRouter.stack, [const HomeScreenRoute()]);
    });

    test('a link request selects the class it names', () async {
      await notificationRouter.open(
        CorePush.tryParse({
              'code': CorePushCode.linkRequest.wire,
              'params': jsonEncode({'cohort_id': secondClass.id}),
            }) ??
            const CorePush(),
      );
      await pumpEventQueue();

      expect(bootstrapCubit.state.selectedCohort, secondClass);
    });

    test('a link request opens «الطلبات»', () async {
      await notificationRouter.open(
        CorePush.tryParse({
              'code': CorePushCode.linkRequest.wire,
              'params': jsonEncode({'cohort_id': firstClass.id}),
            }) ??
            const CorePush(),
      );

      expect(appRouter.stack.last, const ServantRequestsRoute());
    });

    test('an edit request opens «الطلبات»', () async {
      await notificationRouter.open(
        CorePush.tryParse({'code': CorePushCode.editRequest.wire}) ??
            const CorePush(),
      );

      expect(appRouter.stack.last, const ServantRequestsRoute());
    });

    test('a second request push does not open «الطلبات» twice', () async {
      final push =
          CorePush.tryParse({'code': CorePushCode.linkRequest.wire}) ??
          const CorePush();

      await notificationRouter.open(push);
      await notificationRouter.open(push);

      expect(appRouter.stack, const [
        HomeScreenRoute(),
        ServantRequestsRoute(),
      ]);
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
