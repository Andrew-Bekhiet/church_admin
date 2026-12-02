import 'dart:async';

import 'package:church_admin/church_admin.dart';

class CoreNotificationRouter {
  static bool maybeHandle(Notification notification) {
    final code = notification.additionalData?['code']?.toString();
    if (code == null || !code.startsWith('core')) return false;

    final targetTab = switch (code) {
      'coreFollowUp' => HomeTab.servantClass,
      'coreLinkRequest' || 'coreEditRequest' => HomeTab.servantRequests,
      'coreLevelUp' ||
      'coreMedal' ||
      'coreRuleChanged' => HomeTab.servantNotebook,
      'coreNotification' => HomeTab.servantAccount,
      _ => HomeTab.servantAccount,
    };

    final homeCubit = HomeCubit.I;
    final targetIndex = HomeMode.spiritualNotebook.tabs.indexOf(targetTab);
    unawaited(
      homeCubit
          .changeMode(HomeMode.spiritualNotebook, HomeModeSwitchEntry.drawer)
          .then((_) {
            if (homeCubit.isClosed) return;
            if (targetIndex != -1) {
              homeCubit.selectTab(targetIndex);
            }
          })
          .catchError((Object _) => null),
    );

    return true;
  }
}
