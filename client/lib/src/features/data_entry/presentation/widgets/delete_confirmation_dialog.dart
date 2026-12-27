import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:material_ui/material_ui.dart';

class DeleteConfirmationDialog extends StatelessWidget {
  final String objectName;

  const DeleteConfirmationDialog({required this.objectName, super.key});

  @override
  Widget build(BuildContext context) {
    return ConfirmationDialog(
      title: 'هل تريد حذف $objectName؟',
      explanation: 'لا يمكن التراجع عن الحذف.',
      confirmLabel: 'حذف',
      isDestructive: true,
    );
  }
}
