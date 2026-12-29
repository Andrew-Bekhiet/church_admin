import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';

extension NotificationPrefInWords on NotificationPref {
  /// What the servant reads for [kind]; the Core sends the kind only.
  String labelIn(Translations texts) =>
      switch (NotificationKind.maybeFromWire(kind)) {
        final kind? => texts.notebookAccount.notifications.kind(kind: kind),
        null => texts.notebookAccount.notifications.unknownKind,
      };
}
