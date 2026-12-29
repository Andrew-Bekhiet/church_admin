import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_verses_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_text.dart';
import 'package:material_ui/material_ui.dart';

class VersesMessageField<E extends Object> extends StatelessWidget {
  final AdvancedTextFieldController<E> field;
  final Key inputKey;
  final Key errorKey;
  final String Function(E error) translateError;

  const VersesMessageField({
    required this.field,
    required this.inputKey,
    required this.errorKey,
    required this.translateError,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return AdvancedFieldBuilder<String, E>(
      field: field,
      builder: (_, message, _) => AdvancedTextInput<E>(
        key: inputKey,
        field: field,
        labelText: texts.notebookVerses.sheet.message,
        maxLines: null,
        textInputAction: TextInputAction.newline,
        counterText: texts.notebook.valueOfGoal(
          value: message.value.coreLength,
          goal: SplitVersesError.maxMessageLength,
        ),
        translateError: translateError,
        errorKey: errorKey,
      ),
    );
  }
}
