import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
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
  Widget build(BuildContext context) => AdvancedFieldBuilder<String, E>(
    field: field,
    builder: (context, message, _) => AdvancedTextInput<E>(
      key: inputKey,
      field: field,
      labelText: 'رسالة (لو حابب)',
      maxLines: null,
      textInputAction: TextInputAction.newline,
      counterText:
          '${message.value.coreLength.inArabicDigits} من '
          '${SplitVersesError.maxMessageLength.inArabicDigits}',
      translateError: translateError,
      errorKey: errorKey,
    ),
  );
}
