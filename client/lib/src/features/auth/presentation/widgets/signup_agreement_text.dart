import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

class SignupAgreementText extends StatelessWidget {
  final TapGestureRecognizer termsOfServiceRecognizer;
  final TapGestureRecognizer privacyPolicyRecognizer;

  const SignupAgreementText({
    required this.termsOfServiceRecognizer,
    required this.privacyPolicyRecognizer,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).auth;
    final bodySmall = TextTheme.of(context).bodySmall;
    final linkStyle = bodySmall?.copyWith(
      color: ColorScheme.of(context).primary,
    );

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: bodySmall,
        children: [
          TextSpan(
            text: texts.agreement.prefix,
          ),
          TextSpan(
            style: linkStyle,
            text: texts.agreement.terms,
            recognizer: termsOfServiceRecognizer,
          ),
          TextSpan(text: texts.agreement.and),
          TextSpan(
            style: linkStyle,
            text: texts.agreement.privacy,
            recognizer: privacyPolicyRecognizer,
          ),
        ],
      ),
    );
  }
}
