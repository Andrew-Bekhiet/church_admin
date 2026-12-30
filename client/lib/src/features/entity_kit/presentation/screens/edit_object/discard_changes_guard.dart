import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/discard_changes_dialog.dart';
import 'package:material_ui/material_ui.dart';

class DiscardChangesGuard extends StatelessWidget {
  final AdvancedFormController form;
  final ViewableWithID Function() editedEntity;
  final Widget child;

  const DiscardChangesGuard({
    required this.form,
    required this.editedEntity,
    required this.child,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AdvancedFormState>(
      valueListenable: form,
      builder: (context, formState, _) => PopScope(
        canPop: !formState.wasModified,
        onPopInvokedWithResult: (didPop, result) =>
            _confirmExit(context, didPop: didPop, result: result),
        child: child,
      ),
    );
  }

  Future<void> _confirmExit(
    BuildContext context, {
    required bool didPop,
    required Object? result,
  }) async {
    if (didPop) return;

    await DiscardChangesDialog.popAfterConfirmingDiscard(
      context,
      wasModified: form.value.wasModified,
      editedEntity: editedEntity,
      result: result,
    );
  }
}
