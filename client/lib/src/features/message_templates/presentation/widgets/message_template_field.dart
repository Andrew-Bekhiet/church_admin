import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/message_templates/presentation/message_template_editing_controller.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MessageTemplateField extends StatelessWidget {
  final String label;
  final MessageTemplateEditingController controller;

  const MessageTemplateField({
    required this.label,
    required this.controller,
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
                label: Text(
                  Translations.of(context).messageTemplates.field
                      .insert(field: field.label),
                ),
                onPressed: () => controller.insertPlaceholder(field),
              ),
          ],
        ),
      ],
    );
  }
}

abstract final class MessageTemplateFieldKeys extends WidgetKeys {
  static const Key textField = ValueKey((MessageTemplateFieldKeys, #textField));

  static Key insertButtonFor(FieldMetadata field) =>
      ValueKey((MessageTemplateFieldKeys, #insertButtonFor, field.name));
}
