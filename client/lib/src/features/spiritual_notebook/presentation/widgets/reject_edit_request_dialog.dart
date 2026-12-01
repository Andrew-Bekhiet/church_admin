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
      title: Text('ترفض تعديل ${widget.displayName}؟'),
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
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('رجوع'),
        ),
        FilledButton(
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
