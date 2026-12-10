import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:kaisel/kaisel.dart';

class CoreNotificationRouter {
  /// Takes a Core push (its `code` starts with `core`) that opens something
  /// here away from Church Admin's notification dialog, and opens it.
  /// Returns false for any other push, a Core one included.
  static bool maybeOpenFor(Notification notification) {
    final push = CorePush.tryParse(notification.additionalData);
    if (push == null || !_opensSomething(push.code)) return false;

    final router = CoreNotificationRouter(
      bootstrapCubit: SpiritualNotebookBootstrapCubit.I,
      appRouter: $appRouter.router,
    );
    unawaited(router.open(push));

    return true;
  }

  /// Whether a push of [code] opens something here.
  static bool _opensSomething(CorePushCode? code) => switch (code) {
    CorePushCode.medal ||
    CorePushCode.ruleChanged ||
    CorePushCode.levelUp ||
    CorePushCode.notification ||
    CorePushCode.linkRequest ||
    CorePushCode.editRequest => true,
    CorePushCode.followUp || null => false,
  };

  final SpiritualNotebookBootstrapCubit _bootstrapCubit;
  final KaiselRouter<AppRoute> _appRouter;

  const CoreNotificationRouter({
    required this._bootstrapCubit,
    required this._appRouter,
  });

  /// Opens what the push is about: the servant's own medals or rule, his
  /// notebook, or «الطلبات».
  Future<void> open(CorePush push) async {
    if (push.profileId case final profileId?) {
      await _openOwnNotebookPush(push, profileId);
    }
    if (push.code case CorePushCode.linkRequest || CorePushCode.editRequest) {
      await _openRequestPush(push);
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
      CorePushCode.medal => ServantOwnMedalsRoute(profileId: profileId),
      CorePushCode.ruleChanged => ServantOwnRuleRoute(
        profileId: profileId,
        displayName: profile.displayName,
      ),
      CorePushCode.levelUp ||
      CorePushCode.notification => const ServantNotebookRoute(),
      CorePushCode.followUp ||
      CorePushCode.linkRequest ||
      CorePushCode.editRequest ||
      null => null,
    };
    if (route != null) await _appRouter.push(route);
  }

  /// A push about a new join or edit request: selects the class it names,
  /// whose invite link «الطلبات» then offers, and opens «الطلبات», which
  /// lists it with the rest and counts them again for the bell.
  Future<void> _openRequestPush(CorePush push) async {
    if (push.coreCohortId case final coreCohortId?) {
      await _bootstrapCubit.loadAndSelectCohortByCoreId(coreCohortId);
    }
    await _appRouter.pushOrReplaceTop(const ServantRequestsRoute());
  }
}
