import 'dart:async';

import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/notifications/domain/models/notification.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_push.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_push_code.dart';
import 'package:kaisel/kaisel.dart';

class CoreNotificationRouter {
  /// Takes a Core push (its `code` starts with `core`) that opens something
  /// here away from Church Admin's notification dialog, and opens it.
  /// Returns false for any other push, a Core one included.
  static bool maybeOpenFor(
    Notification notification, {
    required KaiselRouter<AppRoute> appRouter,
    required FeatureFlagsRepository featureFlags,
    required SpiritualNotebookBootstrapCubit Function() readBootstrapCubit,
  }) {
    final push = CorePush.tryParse(notification.additionalData);
    if (push == null) return false;

    if (!_opensSomething(push.code, featureFlags: featureFlags)) return false;

    final router = CoreNotificationRouter(
      bootstrapCubit: readBootstrapCubit(),
      appRouter: appRouter,
      featureFlags: featureFlags,
    );
    unawaited(router.open(push));

    return true;
  }

  // Whether a push of [code] opens something here. A follow-up push opens
  // «فصلي» only while follow-up is on; while it is off, the dialog shows it.
  static bool _opensSomething(
    CorePushCode? code, {
    required FeatureFlagsRepository featureFlags,
  }) => switch (code) {
    CorePushCode.medal ||
    CorePushCode.ruleChanged ||
    CorePushCode.levelUp ||
    CorePushCode.notification ||
    CorePushCode.linkRequest ||
    CorePushCode.editRequest => true,
    CorePushCode.followUp => featureFlags.enableSpiritualNotebookSupervision,
    null => false,
  };

  final SpiritualNotebookBootstrapCubit _bootstrapCubit;
  final KaiselRouter<AppRoute> _appRouter;
  final FeatureFlagsRepository _featureFlags;

  const CoreNotificationRouter({
    required this._bootstrapCubit,
    required this._appRouter,
    required this._featureFlags,
  });

  /// Opens what the push is about: the servant's own medals or rule, his
  /// notebook, the class it names, «الطلبات» or its follow-up.
  Future<void> open(CorePush push) async {
    if (push.profileId case final profileId?) {
      await _openOwnNotebookPush(push, profileId);
    }
    switch (push.code) {
      case CorePushCode.followUp:
        await _openFollowUpPush(push);

      case CorePushCode.linkRequest || CorePushCode.editRequest:
        await _selectCohortOf(push);
        await _appRouter.pushOrReplaceTop(const ServantRequestsRoute());

      // A push of his own notebook names no class, and opened above.
      case CorePushCode.levelUp ||
          CorePushCode.medal ||
          CorePushCode.ruleChanged ||
          CorePushCode.notification ||
          null:
        break;
    }
  }

  // A follow-up push opens «فصلي» on the class it names; while follow-up is
  // off (`spiritual_notebook_supervision`) it is ignored.
  Future<void> _openFollowUpPush(CorePush push) async {
    if (!_featureFlags.enableSpiritualNotebookSupervision) return;

    await _selectCohortOf(push);
    await _appRouter.pushOrReplaceTop(const ServantClassRoute());
  }

  Future<void> _selectCohortOf(CorePush push) async {
    if (push.coreCohortId case final coreCohortId?) {
      await _bootstrapCubit.loadAndSelectCohortByCoreId(coreCohortId);
    }
  }

  // A push about the servant's own notebook: only for the signed-in
  // servant's profile, so one left over from a previous account is ignored.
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
}
