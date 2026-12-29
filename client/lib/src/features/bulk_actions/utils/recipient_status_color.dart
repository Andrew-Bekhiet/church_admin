import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:material_ui/material_ui.dart';

extension RecipientStatusColor on RecipientStatus {
  Color colorIn(ColorScheme colorScheme) => switch (this) {
    RecipientStatus.sent => colorScheme.primary,
    RecipientStatus.notSent || RecipientStatus.openFailed => colorScheme.error,
    RecipientStatus.skipped => colorScheme.outline,
    RecipientStatus.pending => colorScheme.outlineVariant,
  };
}
