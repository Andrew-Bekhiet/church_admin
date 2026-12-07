import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// «ترفض تعديل …؟» with an optional reason the person reads; gives back the
/// rejection, or null when the servant goes back.
class RejectEditRequestDialog extends StatefulWidget {
  static Future<EditRequestRejection?> show(
    BuildContext context, {
    required String displayName,
  }) => showDialog<EditRequestRejection>(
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
  final _form = ServantMessageFormController(
    maxLength: ServantMessageFormController.rejectionReasonMaxLength,
  );

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('ترفض تعديل ${widget.displayName}؟'),
      content: AdvancedTextInput<ServantMessageError>(
        key: RejectEditRequestDialogKeys.reasonField,
        field: _form.text,
        translateError: ServantMessageError.messageOf,
        labelText: 'سبب الرفض (اختياري)',
        maxLength: ServantMessageFormController.rejectionReasonMaxLength,
        maxLines: 2,
      ),
      actions: [
        TextButton(
          key: RejectEditRequestDialogKeys.cancelButton,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('رجوع'),
        ),
        FilledButton(
          key: RejectEditRequestDialogKeys.confirmButton,
          onPressed: () => unawaited(_confirm()),
          child: const Text('ارفض التعديل'),
        ),
      ],
    );
  }

  Future<void> _confirm() async {
    if (!await _form.validate() || !mounted) return;
    Navigator.of(
      context,
    ).pop(EditRequestRejection(reason: _form.trimmedText));
  }

  @override
  void dispose() {
    _form.dispose();

    super.dispose();
  }
}

abstract final class RejectEditRequestDialogKeys extends WidgetKeys {
  static const Key reasonField = ValueKey(
    (RejectEditRequestDialogKeys, #reasonField),
  );
  static const Key cancelButton = ValueKey(
    (RejectEditRequestDialogKeys, #cancelButton),
  );
  static const Key confirmButton = ValueKey(
    (RejectEditRequestDialogKeys, #confirmButton),
  );
}
