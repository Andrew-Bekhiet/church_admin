import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:kaisel/kaisel.dart';

class CoreNotificationRouter {
  static bool maybeOpenNotebookTabFor(Notification notification) {
    final push = CorePush.tryParse(notification.additionalData);
    if (push == null) return false;

    final router = CoreNotificationRouter(
      homeCubit: HomeCubit.I,
      bootstrapCubit: SpiritualNotebookBootstrapCubit.I,
      appRouter: $appRouter.router,
    );
    unawaited(router.open(push));

    return true;
  }

  final HomeCubit _homeCubit;
  final SpiritualNotebookBootstrapCubit _bootstrapCubit;
  final KaiselRouter<AppRoute> _appRouter;

  const CoreNotificationRouter({
    required this._homeCubit,
    required this._bootstrapCubit,
    required this._appRouter,
  });

  /// Opens what the push is about (church-admin.md §B11's table): its tab,
  /// then the cohort it names, or the servant's own medals or rule.
  Future<void> open(CorePush push) async {
    await _homeCubit.openTabFromNotification(
      HomeMode.spiritualNotebook,
      push.tab,
    );

    if (push.profileId case final profileId?) {
      await _openOwnNotebookPush(push, profileId);
    }
    if (push.coreCohortId case final coreCohortId?) {
      await _bootstrapCubit.selectCohortByCoreId(coreCohortId);
    }
    if (push.tab == HomeTab.servantRequests) {
      await _bootstrapCubit.refreshPendingRequestsCount();
    }
  }

  /// A push about the servant's own notebook: only for the signed-in
  /// servant's profile, so one left over from a previous account is ignored.
  Future<void> _openOwnNotebookPush(CorePush push, String profileId) async {
    await _bootstrapCubit.load();
    final profile = _bootstrapCubit.state.profile;
    if (profile == null || profile.id != profileId) return;

    if (push.inboxItemId case final inboxItemId?) {
      unawaited(
        _bootstrapCubit.markInboxItemOpened(
          profileId: profileId,
          inboxItemId: inboxItemId,
        ),
      );
    }

    final route = switch (push.code) {
      CorePushCode.medal => ServantOwnMedalsRoute(
        profileId: profileId,
        firstName: profile.displayName,
      ),
      CorePushCode.ruleChanged => ServantOwnRuleRoute(
        profileId: profileId,
        displayName: profile.displayName,
      ),
      CorePushCode.followUp ||
      CorePushCode.linkRequest ||
      CorePushCode.editRequest ||
      CorePushCode.levelUp ||
      CorePushCode.notification ||
      null => null,
    };
    if (route != null) await _appRouter.push(route);
  }
}
