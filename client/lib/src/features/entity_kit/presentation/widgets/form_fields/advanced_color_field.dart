import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/color_picker_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/tappable_input_field.dart';
import 'package:flex_color_picker/flex_color_picker.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class AdvancedColorField<E extends Object> extends StatelessWidget {
  final AdvancedFieldController<Color?, E> field;
  final ErrorTranslator<E> translateError;

  const AdvancedColorField({
    required this.field,
    required this.translateError,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).entityKit;

    return AdvancedFieldBuilder<Color?, E>(
      field: field,
      builder: (context, state, _) {
        final color = state.value;
        final error = state.error;

        return TappableInputField<Color?>(
          value: color,
          isEmpty: false,
          focusNode: field.focusNode,
          decoration: InputDecoration(
            labelText: texts.colorField.label,
            errorText: error == null ? null : translateError(error),
            suffixIcon: color != null && !state.readOnly
                ? IconButton(
                    key: AdvancedColorFieldKeys.clearButton,
                    tooltip: texts.colorField.clearTooltip,
                    onPressed: () => field.setValue(null),
                    icon: const Icon(Symbols.delete),
                  )
                : null,
          ),
          onTap: state.readOnly ? null : () => _select(context),
          child: ColorIndicator(
            width: 50,
            height: 50,
            borderRadius: 20,
            color: color ?? Colors.transparent,
          ),
        );
      },
    );
  }

  Future<void> _select(BuildContext context) async {
    final picked = await ColorPickerDialog.pick(
      context,
      initial: field.fieldValue ?? Theme.of(context).primaryColor,
    );

    if (picked != null && !field.isDisposed && picked != field.fieldValue) {
      field.setValue(picked);
    }
  }
}

abstract final class AdvancedColorFieldKeys extends WidgetKeys {
  static const Key clearButton = ValueKey((
    AdvancedColorFieldKeys,
    #clearButton,
  ));
}
