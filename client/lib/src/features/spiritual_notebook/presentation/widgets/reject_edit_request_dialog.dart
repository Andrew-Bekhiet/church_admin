import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class RejectEditRequestDialog extends StatefulWidget {
  static Future<String?> show(
    BuildContext context, {
    required String displayName,
  }) => showDialog<String>(
    context: context,
    builder: (context) => RejectEditRequestDialog(displayName: displayName),
  );

  final String displayName;

  const RejectEditRequestDialog({required this.displayName, super.key});

  @override
  State<RejectEditRequestDialog> createState() =>
      _RejectEditRequestDialogState();
}

class _RejectEditRequestDialogState extends State<RejectEditRequestDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'ترفض تعديل ${widget.displayName}؟',
        key: RejectEditRequestDialogKeys.title,
      ),
      content: TextField(
        key: ServantRequestsScreenKeys.rejectEditReasonField,
        controller: _controller,
        maxLength: 200,
        maxLines: 2,
        decoration: const InputDecoration(
          labelText: 'سبب الرفض (اختياري)',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          key: RejectEditRequestDialogKeys.cancelButton,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('رجوع'),
        ),
        FilledButton(
          key: RejectEditRequestDialogKeys.confirmButton,
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('ارفض التعديل'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }
}

abstract final class RejectEditRequestDialogKeys extends WidgetKeys {
  static const Key title = ValueKey((RejectEditRequestDialogKeys, #title));
  static const Key cancelButton = ValueKey(
    (RejectEditRequestDialogKeys, #cancelButton),
  );
  static const Key confirmButton = ValueKey(
    (RejectEditRequestDialogKeys, #confirmButton),
  );
}
