import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:material_ui/material_ui.dart';

class AdvancedGenderField<E extends Object> extends StatelessWidget {
  final AdvancedFieldController<Gender, E> field;
  final String? label;
  final String? maleLabel;
  final String? femaleLabel;
  final String anyLabel;
  final bool Function(Gender gender)? isOptionEnabled;

  const AdvancedGenderField({
    required this.field,
    required this.anyLabel,
    this.label,
    this.maleLabel,
    this.femaleLabel,
    this.isOptionEnabled,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).entityKit.genderField;
    final optionStyle = TextTheme.of(context).titleMedium;
    final disabledOptionStyle = optionStyle?.copyWith(
      color: Theme.of(context).disabledColor,
    );

    return AdvancedFieldBuilder<Gender, E>(
      field: field,
      builder: (_, state, _) => InputDecorator(
        decoration: InputDecoration(
          labelText: label ?? texts.label,
          enabled: !state.readOnly,
        ),
        child: RadioGroup<Gender>(
          groupValue: state.value,
          onChanged: _maybeSetValue,
          child: Row(
            children: [
              for (final (gender, optionLabel, flex) in [
                (Gender.any, anyLabel, 5),
                (Gender.male, maleLabel ?? texts.male, 4),
                (Gender.female, femaleLabel ?? texts.female, 4),
              ])
                Expanded(
                  flex: flex,
                  child: Row(
                    children: [
                      Radio<Gender>(
                        enabled: !state.readOnly && _isEnabled(gender),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        value: gender,
                      ),
                      GestureDetector(
                        onTap: state.readOnly || !_isEnabled(gender)
                            ? null
                            : () => field.setValue(gender),
                        child: Text(
                          optionLabel,
                          key: AdvancedGenderFieldKeys.optionFor(gender),
                          style: _isEnabled(gender)
                              ? optionStyle
                              : disabledOptionStyle,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  bool _isEnabled(Gender gender) => isOptionEnabled?.call(gender) ?? true;

  void _maybeSetValue(Gender? gender) {
    if (gender != null) field.setValue(gender);
  }
}

abstract final class AdvancedGenderFieldKeys extends WidgetKeys {
  static Key optionFor(Gender gender) =>
      ValueKey((AdvancedGenderFieldKeys, #optionFor, gender));
}
