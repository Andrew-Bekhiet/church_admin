import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// «ترفض تعديل …؟» with an optional reason the person reads; gives back the
/// rejection, or null when the servant goes back.
class RejectEditRequestDialog extends StatefulWidget {
  static Future<EditRequestRejection?> show(
    BuildContext context, {
    required String displayName,
  }) async => switch (await showDialog<Object>(
    context: context,
    builder: (context) => RejectEditRequestDialog(displayName: displayName),
  )) {
    final EditRequestRejection rejection => rejection,
    _ => null,
  };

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
    return ConfirmationDialog(
      title: 'ترفض تعديل ${widget.displayName}؟',
      confirmLabel: 'ارفض التعديل',
      cancelLabel: 'رجوع',
      isDestructive: true,
      form: (
        AdvancedTextInput<ServantMessageError>(
          key: RejectEditRequestDialogKeys.reasonField,
          field: _form.text,
          translateError: ServantMessageError.messageOf,
          labelText: 'سبب الرفض (اختياري)',
          maxLength: ServantMessageFormController.rejectionReasonMaxLength,
          maxLines: 2,
        ),
        _rejection,
      ),
    );
  }

  Future<EditRequestRejection?> _rejection() async => await _form.validate()
      ? EditRequestRejection(reason: _form.trimmedText)
      : null;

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
  static const Key cancelButton = ConfirmationDialogKeys.cancelButton;
  static const Key confirmButton = ConfirmationDialogKeys.confirmButton;
}
