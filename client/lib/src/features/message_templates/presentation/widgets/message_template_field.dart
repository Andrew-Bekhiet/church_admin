import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MessageTemplateField extends StatelessWidget {
  final String label;
  final MessageTemplateEditingController controller;
  final Widget? trailing;

  const MessageTemplateField({
    required this.label,
    required this.controller,
    this.trailing,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        ExcludeSemantics(child: Text(label, style: textTheme.titleSmall)),
        Semantics(
          label: label,
          child: TextField(
            key: MessageTemplateFieldKeys.textField,
            controller: controller,
            minLines: 4,
            maxLines: null,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              filled: true,
              fillColor: colorScheme.surfaceContainerLowest,
            ),
          ),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final field in controller.fields)
              OutlinedButton.icon(
                key: MessageTemplateFieldKeys.insertButtonFor(field),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.onSurface,
                  side: BorderSide(color: colorScheme.primary, width: 1.5),
                ),
                icon: const Icon(Symbols.add),
                label: Text('أدرج ${field.label}'),
                onPressed: () => controller.insertPlaceholder(field),
              ),
            ?trailing,
          ],
        ),
      ],
    );
  }
}

abstract final class MessageTemplateFieldKeys {
  static const Key textField = ValueKey('Message Template Text Field Key');

  static Key insertButtonFor(FieldMetadata field) =>
      ValueKey('Message Template Insert ${field.name} Key');
}
