import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/domain/entity/viewable.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/application/viewable_object_list_controller.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/multi_object_selection_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_input_field.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AdvancedMultiObjectSelectionField<T extends Viewable, E extends Object>
    extends StatelessWidget {
  final AdvancedFieldController<Set<T>, E> field;
  final String label;
  final ErrorTranslator<E> translateError;
  final ViewableObjectListController<T> Function(Stream<String?>)
  listController;
  final Widget Function(Set<T>) previewBuilder;
  final Future<T> Function(String)? onCreateCustom;

  const AdvancedMultiObjectSelectionField({
    required this.field,
    required this.label,
    required this.translateError,
    required this.listController,
    required this.previewBuilder,
    this.onCreateCustom,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AdvancedFieldBuilder<Set<T>, E>(
      field: field,
      builder: (context, state, _) {
        final selected = state.value;
        final error = state.error;

        return TappableInputField<Set<T>>(
          value: selected,
          isEmpty: false,
          focusNode: field.focusNode,
          decoration: InputDecoration(
            labelText: label,
            errorText: error == null ? null : translateError(error),
            errorMaxLines: 2,
            suffixIcon: selected.isNotEmpty && !state.readOnly
                ? IconButton(
                    tooltip: Translations.of(context)
                        .entityKit
                        .objectSelection
                        .clearTooltip,
                    onPressed: () => field.setValue(<T>{}),
                    icon: const Icon(Symbols.delete),
                  )
                : null,
          ),
          onTap: state.readOnly ? null : () => _select(context),
          child: previewBuilder(selected),
        );
      },
    );
  }

  Future<void> _select(BuildContext context) async {
    final result = await showDialog<Set<T>>(
      context: context,
      builder: (_) => MultiObjectSelectionDialog<T>(
        fieldLabel: label,
        selected: field.fieldValue,
        listController: listController,
        onCreateCustom: onCreateCustom,
      ),
    );

    if (result != null && !field.isDisposed && result != field.fieldValue) {
      field.setValue(result);
    }
  }
}
