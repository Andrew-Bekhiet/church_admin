import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_result.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_input_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AdvancedSingleObjectSelectionField<
  T extends ViewableWithID,
  E extends Object
>
    extends ConsumerWidget {
  final AdvancedFieldController<T?, E> field;
  final String label;
  final ErrorTranslator<E> translateError;
  final ViewableObjectListController<T> Function(Stream<String?>)
  listController;
  final Widget Function(T) previewBuilder;
  final ValueChanged<T?>? onChanged;
  final ValueChanged<T>? onCreated;
  final Future<T> Function(String)? onCreateCustom;
  final bool clearable;
  final int? errorMaxLines;
  final String? helperText;

  const AdvancedSingleObjectSelectionField({
    required this.field,
    required this.label,
    required this.translateError,
    required this.listController,
    required this.previewBuilder,
    this.clearable = true,
    this.onChanged,
    this.onCreated,
    this.onCreateCustom,
    this.errorMaxLines,
    this.helperText,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AdvancedFieldBuilder<T?, E>(
      field: field,
      builder: (context, state, _) {
        final selected = state.value;
        final error = state.error;

        return TappableInputField<T?>(
          value: selected,
          isEmpty: selected == null,
          focusNode: field.focusNode,
          decoration: InputDecoration(
            labelText: label,
            errorText: error == null ? null : translateError(error),
            errorMaxLines: errorMaxLines,
            helperText: helperText,
            helperMaxLines: 5,
            suffixIcon: clearable && selected != null && !state.readOnly
                ? IconButton(
                    key: AdvancedSingleObjectSelectionFieldKeys.clearButton,
                    tooltip: Translations.of(context)
                        .entityKit
                        .objectSelection
                        .clearTooltip,
                    onPressed: () => _change(null),
                    icon: const Icon(Symbols.delete),
                  )
                : null,
          ),
          onTap: state.readOnly ? null : () => _select(context, ref),
          child: selected == null ? null : previewBuilder(selected),
        );
      },
    );
  }

  void _change(T? value) => (onChanged ?? field.setValue)(value);

  Future<void> _select(BuildContext context, WidgetRef ref) async {
    final canCreate =
        onCreateCustom != null &&
        ref.read(featureFlagsRepoProvider).canAddCustomObjects<T>();

    final result = await showDialog<ObjectSelectionResult<T>>(
      context: context,
      builder: (_) => ObjectSelectionDialog<T>(
        fieldLabel: label,
        listController: listController,
        canCreateFromSearch: canCreate,
      ),
    );

    if (field.isDisposed || !context.mounted) return;

    switch (result) {
      case null:
        return;

      case NewObjectNamed<T>(:final name):
        if (onCreateCustom case final createCustom?) {
          await _createAndSelect(context, createCustom, name);
        }

      case ObjectSelected<T>(:final object):
        if (object != field.fieldValue) _change(object);
    }
  }

  Future<void> _createAndSelect(
    BuildContext context,
    Future<T> Function(String) createCustom,
    String newName,
  ) async {
    final valueBeforeCreating = field.fieldValue;
    final T created;
    try {
      created = await createCustom(newName);
    } on Exception catch (error, stackTrace) {
      if (field.isDisposed || !context.mounted) return;

      await LoggingService.I.showErrorDialogAndReport(
        context,
        LogRecord(
          error: error,
          stackTrace: stackTrace,
          data: {'objectType': '$T'},
        ),
      );

      return;
    }
    if (field.isDisposed || field.fieldValue != valueBeforeCreating) return;

    (onCreated ?? _change)(created);
  }
}

abstract final class AdvancedSingleObjectSelectionFieldKeys extends WidgetKeys {
  static const Key clearButton = ValueKey((
    AdvancedSingleObjectSelectionFieldKeys,
    #clearButton,
  ));
}
