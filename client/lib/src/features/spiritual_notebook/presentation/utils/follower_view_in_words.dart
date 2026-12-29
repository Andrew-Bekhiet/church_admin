import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';

extension FollowerViewInWords on FollowerView {
  /// What he may do with the notebook, in words.
  String permissionsIn(Translations texts) => [
    for (final permission in permissions)
      switch (permission) {
        CoreServantPermission.view =>
          texts.notebookAccount.followers.permission.view,
        CoreServantPermission.setRule =>
          texts.notebookAccount.followers.permission.setRule,
        CoreServantPermission.followServants =>
          texts.notebookAccount.followers.permission.followServants,
      },
  ].join(' · ');

  /// When he last looked, as a Cairo day.
  String lastViewedIn(Translations texts) => switch (lastViewedAt) {
    final viewedAt? => texts.notebookAccount.followers.lastViewed(
      date: CairoDay.of(viewedAt).wire.leftToRightDate,
    ),
    null => texts.notebookAccount.followers.neverViewed,
  };
}
