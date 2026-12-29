import 'dart:async';

import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/object_form_controller.dart';
import 'package:church_admin/src/features/entity_kit/application/object_edit/object_save_cubit.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/to_json.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_with_id_and_image.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_edit_error.dart';
import 'package:church_admin/src/features/entity_kit/domain/object_edit/object_save_outcome.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/discard_changes_guard.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/object_delete_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/object_save_button.dart';
import 'package:church_admin/src/features/entity_kit/presentation/screens/edit_object/object_save_progress_snack_bar.dart';
import 'package:church_admin/src/features/entity_kit/presentation/utils/save_error_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_photo_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/move_out_of_sight_confirmation_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/saved_message.dart';
import 'package:church_admin/src/features/entity_kit/utils/focus_first_invalid_field.dart';
import 'package:material_ui/material_ui.dart';

class EditObjectScaffold<T extends ViewableWithIDAndImage>
    extends StatefulWidget {
  static const double floatingActionButtonClearance = 120;

  final ObjectFormController<T> form;
  final ObjectSaveCubit<T> saveCubit;
  final bool Function(T saved) canDelete;
  final AppRoute Function(T created) detailsRouteOf;
  final Widget fields;
  final String? nameHint;
  final String? movedOutOfSightMessage;

  const EditObjectScaffold({
    required this.form,
    required this.saveCubit,
    required this.canDelete,
    required this.detailsRouteOf,
    required this.fields,
    this.movedOutOfSightMessage,
    this.nameHint,
    super.key,
  });

  @override
  State<EditObjectScaffold<T>> createState() => _EditObjectScaffoldState<T>();
}

class _EditObjectScaffoldState<T extends ViewableWithIDAndImage>
    extends State<EditObjectScaffold<T>> {
  ObjectFormController<T> get _form => widget.form;

  T get _editedEntity => _form.savedObject ?? _form.initialDraft;

  @override
  Widget build(BuildContext context) {
    return ObjectSaveProgressSnackBar(
      progress: widget.saveCubit,
      child: DiscardChangesGuard(
        form: _form,
        editedEntity: () => _editedEntity,
        child: Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                stretch: true,
                pinned: true,
                expandedHeight: MediaQuery.sizeOf(context).width,
                actions: [
                  if (_form.savedObject case final saved?
                      when widget.canDelete(saved))
                    ObjectDeleteButton<T>(
                      saveCubit: widget.saveCubit,
                      savedObject: saved,
                    ),
                ],
                flexibleSpace: ListenableBuilder(
                  listenable: Listenable.merge([_form.name, _form.color]),
                  builder: (_, _) => AdvancedPhotoField<ObjectEditError>(
                    field: _form.photo,
                    object: _form.toObject(),
                    canDelete: !_form.isCreate,
                    circleCrop: false,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.only(
                  bottom: EditObjectScaffold.floatingActionButtonClearance,
                ),
                sliver: SliverToBoxAdapter(
                  child: FocusScope(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                            ),
                            child: AdvancedTextInput<ObjectEditError>(
                              key: EditObjectScaffoldKeys.nameField,
                              field: _form.name,
                              translateError: (error) =>
                                  Translations.of(context).entityKit
                                      .editError(error: error),
                              labelText: Translations.of(context)
                                  .entityKit
                                  .editObject
                                  .name,
                              hintText: widget.nameHint,
                              keyboardType: TextInputType.name,
                              autofillHints: const [AutofillHints.name],
                              textCapitalization: TextCapitalization.words,
                            ),
                          ),
                          widget.fields,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          floatingActionButton: ObjectSaveButton(
            progress: widget.saveCubit,
            onPressed: _save,
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final texts = Translations.of(context).entityKit;
    final outcome = await widget.saveCubit.submit(
      confirmMoveOutOfSight: _confirmMoveOutOfSight,
    );
    if (!mounted) return;

    switch (outcome) {
      case ObjectSaved(:final object, :final movedOutOfSight):
        _leaveAfterSave(
          object,
          message: movedOutOfSight
              ? widget.movedOutOfSightMessage ??
                    texts.editObject.movedOutOfSight
              : texts.editObject.saved,
          movedOutOfSight: movedOutOfSight,
        );

      case ObjectSavedButPhotoFailed(
        :final object,
        :final movedOutOfSight,
        :final error,
        :final stackTrace,
      ):
        unawaited(
          LoggingService.I.error(
            LogRecord(
              error: error,
              stackTrace: stackTrace,
              data: {'objectType': '$T', 'newObject': _reportable(object)},
            ),
          ),
        );
        _leaveAfterSave(
          object,
          message: texts.editObject.savedButPhotoFailed,
          movedOutOfSight: movedOutOfSight,
        );

      case ObjectSaveFailed(
        :final error,
        :final stackTrace,
        :final attemptedObject,
      ):
        await LoggingService.I.showSaveErrorDialogAndReport(
          context,
          LogRecord(
            error: error,
            stackTrace: stackTrace,
            data: {
              'objectType': '$T',
              'initialObject': _reportable(_form.savedObject),
              'newObject': _reportable(attemptedObject),
            },
          ),
        );

      case InvalidObject():
        _focusFirstInvalidField();

      case ObjectMoveOutOfSightDeclined() ||
          ObjectSaveAlreadyInProgress() ||
          ObjectSaveAbandonedBecauseEditorClosed():
        return;
    }
  }

  Future<bool> _confirmMoveOutOfSight() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const MoveOutOfSightConfirmationDialog(),
    );

    return confirmed ?? false;
  }

  void _focusFirstInvalidField() {
    final invalidFieldCount = _form.countInvalidFieldsAndFocusFirstIfAny();
    if (invalidFieldCount == 0) return;

    AnalyticsService.I.track(
      FirstInvalidFieldFocus(
        _editedEntity,
        invalidFieldCount: invalidFieldCount,
      ),
    );
  }

  void _leaveAfterSave(
    T saved, {
    required String message,
    required bool movedOutOfSight,
  }) {
    final navigator = Navigator.of(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: SavedMessage(
          message,
          key: EditObjectScaffoldKeys.savedMessage,
        ),
      ),
    );

    if (_form.isCreate) {
      unawaited(widget.detailsRouteOf(saved).pushReplacement(context));

      return;
    }

    navigator.pop();
    if (movedOutOfSight) {
      WidgetsBinding.instance.addPostFrameCallback((_) => navigator.pop());
    }
  }

  Object? _reportable(T? object) => switch (object) {
    final ToJson serializable => serializable.toJson(),
    _ => object?.id,
  };
}

abstract final class EditObjectScaffoldKeys extends WidgetKeys {
  static const Key nameField = ValueKey((EditObjectScaffoldKeys, #nameField));
  static const Key savedMessage = ValueKey((
    EditObjectScaffoldKeys,
    #savedMessage,
  ));
}
