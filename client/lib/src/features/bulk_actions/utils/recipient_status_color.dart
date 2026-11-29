import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

extension RecipientStatusColor on RecipientStatus {
  Color colorIn(ColorScheme colorScheme) => switch (this) {
    RecipientStatus.sent => colorScheme.primary,
    RecipientStatus.notSent || RecipientStatus.openFailed => colorScheme.error,
    RecipientStatus.skipped => colorScheme.outline,
    RecipientStatus.pending => colorScheme.outlineVariant,
  };
}
