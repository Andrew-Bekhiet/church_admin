import 'dart:async';

import 'package:church_admin/church_admin.dart';

class CoreNotificationRouter {
  static bool maybeOpenNotebookTabFor(Notification notification) {
    final push = CorePush.tryParse(notification.additionalData);
    if (push == null) return false;

    final router = CoreNotificationRouter(
      homeCubit: HomeCubit.I,
      bootstrapCubit: SpiritualNotebookBootstrapCubit.I,
    );
    unawaited(router.open(push));

    return true;
  }

  final HomeCubit _homeCubit;
  final SpiritualNotebookBootstrapCubit _bootstrapCubit;

  const CoreNotificationRouter({
    required this._homeCubit,
    required this._bootstrapCubit,
  });

  Future<void> open(CorePush push) async {
    await _homeCubit.openTabFromNotification(
      HomeMode.spiritualNotebook,
      push.tab,
    );

    if ((push.profileId, push.inboxItemId) case (
      final profileId?,
      final inboxItemId?,
    )) {
      unawaited(
        _bootstrapCubit.markInboxItemOpened(
          profileId: profileId,
          inboxItemId: inboxItemId,
        ),
      );
    }

    if (push.coreCohortId case final coreCohortId?) {
      await _bootstrapCubit.selectCohortByCoreId(coreCohortId);
    }
    if (push.tab == HomeTab.servantRequests) {
      await _bootstrapCubit.refreshPendingRequestsCount();
    }
  }
}
