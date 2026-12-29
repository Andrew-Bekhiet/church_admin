import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/announced_error_text.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class AdvancedTextInput<E extends Object> extends StatelessWidget {
  final AdvancedTextFieldController<E> field;
  final ErrorTranslator<E> translateError;
  final String? labelText;
  final Widget? label;
  final String? hintText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final bool? autocorrect;
  final bool enableSuggestions;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int? maxLength;
  final String? counterText;
  final int? errorMaxLines;
  final int? maxLines;

  /// With it the error is announced, under this key.
  final Key? errorKey;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const AdvancedTextInput({
    required this.field,
    required this.translateError,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.enableSuggestions = true,
    this.maxLines = 1,
    this.labelText,
    this.label,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.autocorrect,
    this.autofillHints,
    this.inputFormatters,
    this.maxLength,
    this.counterText,
    this.errorMaxLines,
    this.errorKey,
    this.onChanged,
    this.onSubmitted,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return AdvancedFieldBuilder<String, E>(
      field: field,
      builder: (_, state, _) {
        final error = state.error;

        return TextField(
          controller: field.textController,
          focusNode: field.focusNode,
          readOnly: state.readOnly,
          enabled: !state.readOnly,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          autocorrect: autocorrect,
          enableSuggestions: enableSuggestions,
          autofillHints: autofillHints,
          inputFormatters: inputFormatters,
          maxLength: maxLength,
          maxLines: maxLines,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          decoration: InputDecoration(
            labelText: labelText,
            label: label,
            hintText: hintText,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
            counterText: counterText,
            errorMaxLines: errorMaxLines,
            errorText: error == null || errorKey != null
                ? null
                : translateError(error),
            error: switch ((error, errorKey)) {
              (final error?, final key?) => AnnouncedErrorText(
                translateError(error),
                textKey: key,
              ),
              _ => null,
            },
          ),
        );
      },
    );
  }
}
