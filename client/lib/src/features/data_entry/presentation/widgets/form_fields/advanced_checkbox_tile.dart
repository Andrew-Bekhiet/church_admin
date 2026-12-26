import 'package:advanced_forms/advanced_forms.dart';
import 'package:material_ui/material_ui.dart';

class AdvancedCheckboxTile<E extends Object> extends StatelessWidget {
  final AdvancedBooleanFieldController<E> field;
  final String title;
  final String? subtitle;
  final bool enabled;
  final EdgeInsetsGeometry? contentPadding;
  final ValueChanged<bool>? onChanged;

  const AdvancedCheckboxTile({
    required this.field,
    required this.title,
    this.enabled = true,
    this.subtitle,
    this.contentPadding,
    this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AdvancedFieldBuilder<bool, E>(
      field: field,
      builder: (context, state, _) => CheckboxListTile(
        title: Text(title),
        subtitle: switch (subtitle) {
          final subtitle? => Text(subtitle),
          null => null,
        },
        contentPadding: contentPadding,
        value: state.value,
        focusNode: field.focusNode,
        onChanged: state.readOnly || !enabled
            ? null
            : (checked) {
                final isChecked = checked ?? false;
                field.setValue(isChecked);
                onChanged?.call(isChecked);
              },
      ),
    );
  }
}
