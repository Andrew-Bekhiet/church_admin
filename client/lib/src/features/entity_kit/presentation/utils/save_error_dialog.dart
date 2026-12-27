import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/widgets/ca_error_dialog.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/save_refusal.dart';
import 'package:material_ui/material_ui.dart';

extension SaveErrorDialog on LoggingService {
  /// Says in words that the server refused the save; shows any other error as
  /// it is. The report holds the error itself either way.
  Future<void> showSaveErrorDialogAndReport(
    BuildContext context,
    LogRecord record,
  ) async {
    final refusal = SaveRefusal.maybeOf(record.error);
    if (refusal == null) return showErrorDialogAndReport(context, record);

    showDialog<void>(
      context: context,
      builder: (context) => CAErrorDialog(
        exception: record.error!,
        message: Translations.of(context).core.error.changeRefused(
          code: refusal.code,
        ),
      ),
    );

    await error(record);
  }
}
