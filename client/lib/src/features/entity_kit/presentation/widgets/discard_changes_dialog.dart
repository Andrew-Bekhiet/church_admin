import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:material_ui/material_ui.dart';

class DiscardChangesDialog extends StatelessWidget {
  static Future<void> popAfterConfirmingDiscard(
    BuildContext context, {
    required bool wasModified,
    required ViewableWithID Function() editedEntity,
    required Object? result,
  }) async {
    final navigator = Navigator.of(context);
    if (!wasModified) {
      navigator.pop(result);

      return;
    }

    final entity = editedEntity();
    final discard = await showDialog<bool>(
      context: context,
      builder: (_) => const DiscardChangesDialog(),
    );
    final isDiscarded = discard ?? false;
    AnalyticsService.I.track(
      DiscardPromptAnswer(entity, isDiscarded: isDiscarded),
    );

    if (isDiscarded) navigator.pop(result);
  }

  const DiscardChangesDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).entityKit;

    return ConfirmationDialog(
      title: texts.discardChangesDialog.title,
      explanation: texts.discardChangesDialog.explanation,
      confirmLabel: texts.discardChangesDialog.confirm,
      cancelLabel: texts.discardChangesDialog.cancel,
      isDestructive: true,
    );
  }
}
