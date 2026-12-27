import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:material_ui/material_ui.dart';

class DeleteConfirmationDialog extends StatelessWidget {
  final String objectName;

  const DeleteConfirmationDialog({required this.objectName, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).entityKit;

    return ConfirmationDialog(
      title: texts.deleteConfirmationDialog.title(objectName: objectName),
      explanation: texts.deleteConfirmationDialog.explanation,
      confirmLabel: texts.deleteConfirmationDialog.confirm,
      isDestructive: true,
    );
  }
}
