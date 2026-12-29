import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_result.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_form_field.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ObjectSelectionField<T extends ViewableWithID, F extends T?>
    extends ConsumerWidget {
  final ViewableObjectListController<T> Function(Stream<String?>)
  listController;
  final Widget? Function(BuildContext, FormFieldState<F>) builder;
  final F initialValue;
  final String dialogFieldLabel;
  final bool nullable;
  final bool enabled;
  final AutovalidateMode? autovalidateMode;
  final FocusNode? focusNode;
  final InputDecoration? decoration;

  final String? Function(F?)? validator;

  final void Function(F?)? onSaved;
  final void Function(F?)? onChanged;
  final Future<T> Function(String)? onCreateCustom;

  const ObjectSelectionField({
    required this.listController,
    required this.builder,
    required this.initialValue,
    required this.dialogFieldLabel,
    this.nullable = true,
    this.enabled = true,
    this.validator,
    this.autovalidateMode,
    this.onSaved,
    this.onChanged,
    this.onCreateCustom,
    this.focusNode,
    this.decoration,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).entityKit;
    final String effectiveFieldLabel =
        decoration?.labelText ?? dialogFieldLabel;

    return TappableFormField<F>(
      initialValue: initialValue,
      autovalidateMode: autovalidateMode,
      focusNode: focusNode,
      onSaved: onSaved,
      validator:
          validator ??
          (nullable
              ? (_) => null
              : (v) => v == null
                    ? texts.requiredField.chooseMissing(
                        label: effectiveFieldLabel,
                      )
                    : null),
      onTap: enabled ? (state) => _select(context, ref, state) : null,
      decoration: (_, state) {
        final inputDecoration = InputDecoration(
          enabled: enabled,
          labelText: effectiveFieldLabel,
          errorText: state.errorText,
          suffixIcon: nullable && state.value != null
              ? IconButton(
                  tooltip: texts.objectSelection.clearTooltip,
                  onPressed: enabled
                      ? () {
                          state.didChange(null);
                          onChanged?.call(null);
                        }
                      : null,
                  icon: const Icon(Symbols.delete),
                )
              : null,
        );

        return decoration?.copyWith(
              labelText: decoration?.labelText ?? dialogFieldLabel,
              errorText: inputDecoration.errorText,
              suffixIcon: inputDecoration.suffixIcon,
              enabled: enabled,
            ) ??
            inputDecoration;
      },
      builder: builder,
    );
  }

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    FormFieldState<F> state,
  ) async {
    final focusScope = FocusScope.of(context);
    final canCreate =
        onCreateCustom != null &&
        ref.read(featureFlagsRepoProvider).canAddCustomObjects<T>();
    final result = await showDialog<ObjectSelectionResult<T>>(
      context: state.context,
      builder: (_) => ObjectSelectionDialog<T>(
        fieldLabel: dialogFieldLabel,
        listController: listController,
        canCreateFromSearch: canCreate,
      ),
    );
    if (!state.mounted) return;

    final chosen = switch (result) {
      NewObjectNamed<T>(:final name) => await _createCustomOrReportFailure(
        state.context,
        name,
      ),
      ObjectSelected<T>(:final object) => object,
      null => null,
    };
    if (!state.mounted) return;
    if (chosen is! F || chosen == null || chosen == state.value) return;

    state.didChange(chosen);
    onChanged?.call(chosen);
    if (nullable) focusScope.nextFocus();
  }

  Future<T?> _createCustomOrReportFailure(
    BuildContext context,
    String newName,
  ) async {
    final createCustom = onCreateCustom;
    if (createCustom == null) return null;

    try {
      return await createCustom(newName);
    } on Exception catch (error, stackTrace) {
      if (context.mounted) {
        await LoggingService.I.showErrorDialogAndReport(
          context,
          LogRecord(
            error: error,
            stackTrace: stackTrace,
            data: {'objectType': '$T', 'newName': newName},
          ),
        );
      }

      return null;
    }
  }
}
