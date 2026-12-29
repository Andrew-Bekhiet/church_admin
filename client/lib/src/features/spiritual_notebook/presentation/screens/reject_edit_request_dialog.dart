import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_message_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_rejection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_message_error.dart';
import 'package:material_ui/material_ui.dart';

/// «ترفض تعديل …؟» with an optional reason the person reads; gives back the
/// rejection, or null when the servant goes back.
class RejectEditRequestDialog extends StatefulWidget {
  static Future<EditRequestRejection?> show(
    BuildContext context, {
    required String displayName,
  }) => showDialog<EditRequestRejection>(
    context: context,
    builder: (_) => RejectEditRequestDialog(displayName: displayName),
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
    final texts = Translations.of(context);

    return ConfirmationDialog(
      title: texts.notebookRequests.rejectEditDialog.title(
        name: widget.displayName,
      ),
      confirmLabel: texts.notebookRequests.rejectEditDialog.confirm,
      cancelLabel: texts.notebook.actions.back,
      isDestructive: true,
      field: AdvancedTextInput<ServantMessageError>(
        key: RejectEditRequestDialogKeys.reasonField,
        field: _form.text,
        translateError: (error) => texts.notebook.messageError(error: error),
        labelText: texts.notebookRequests.rejectEditDialog.reason,
        maxLength: ServantMessageFormController.rejectionReasonMaxLength,
        maxLines: 2,
      ),
      onConfirm: () => unawaited(_confirm()),
    );
  }

  Future<void> _confirm() async {
    if (!await _form.validate() || !mounted) return;
    context.popIfCurrent(EditRequestRejection(reason: _form.trimmedText));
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
}
