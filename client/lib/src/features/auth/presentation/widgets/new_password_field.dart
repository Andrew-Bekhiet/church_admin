import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:fancy_password_field/fancy_password_field.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class NewPasswordField extends StatefulWidget {
  final TextEditingController? controller;

  /// If given, the password will be checked to not be similar to the email.
  final String Function()? getEmail;

  const NewPasswordField({this.controller, this.getEmail, super.key});

  @override
  State<NewPasswordField> createState() => _NewPasswordFieldState();
}

class _NewPasswordFieldState extends State<NewPasswordField> {
  static const _minPasswordLength = 8;

  final _passwordRulesController = FancyPasswordController();
  late final _passwordController = widget.controller ?? TextEditingController();

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).auth;

    return FancyPasswordField(
      showPasswordIcon: const Icon(Symbols.visibility_off),
      hidePasswordIcon: const Icon(Symbols.visibility),
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validationRules: {
        if (widget.getEmail case final getEmail?)
          PreventEmailSimilarityRule(getEmail: getEmail),
        DigitValidationRule(customText: texts.newPassword.digits),
        UppercaseValidationRule(customText: texts.newPassword.uppercase),
        LowercaseValidationRule(customText: texts.newPassword.lowercase),
        RegexValidationRule(
          name: texts.newPassword.symbols,
          regex:
              '[${RegExp.escape(r"^$.[]{}()?"
              r'"!@#%&/\,><'
              ":;|_~`-")}]',
        ),
        MinCharactersValidationRule(
          _minPasswordLength,
          customText: texts.newPassword.minLength(count: _minPasswordLength),
        ),
      },
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: texts.newPassword.label,
        errorMaxLines: 6,
        errorStyle: const TextStyle(fontSize: 14),
      ),
      autofillHints: const [AutofillHints.newPassword],
      passwordController: _passwordRulesController,
      hasValidationRules: false,
      strengthIndicatorBuilder: (score) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: score,
              color: switch (score) {
                >= 0.9 => Colors.green,
                >= 0.7 => Colors.yellow,
                >= 0.5 => Colors.orange,
                _ => Colors.red,
              },
            ),
            const SizedBox(height: 10),
            Text(
              switch (score) {
                >= 0.9 => texts.newPassword.strong,
                >= 0.7 => texts.newPassword.medium,
                >= 0.5 => texts.newPassword.weak,
                _ => texts.newPassword.veryWeak,
              },
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        );
      },
      controller: _passwordController,
      validator: (password) {
        if (password == null || password.isEmpty) {
          return texts.newPassword.required;
        }

        // Required to reevaluate rules
        _passwordRulesController.onChange(password);

        final reason = _passwordRulesController.ofendingRules
            .map((e) => e.name)
            .join('\n');

        if (reason.isNotEmpty) {
          return texts.newPassword.mustSatisfy(reasons: reason.trim());
        }

        return null;
      },
    );
  }
}

class PreventEmailSimilarityRule extends ValidationRule {
  final String Function() getEmail;

  @override
  String get name => t.auth.newPassword.notContainUsername;

  PreventEmailSimilarityRule({required this.getEmail});

  @override
  bool validate(String value) {
    final email = getEmail();

    if (!email.contains('@')) return true;

    final [username, _] = email.split('@');

    return !value.toLowerCase().contains(username.toLowerCase()) &&
        !value.toLowerCase().contains(email.toLowerCase());
  }
}
