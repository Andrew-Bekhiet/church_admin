import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/auth/presentation/screens/login_screen.dart';
import 'package:material_ui/material_ui.dart';

class AuthModeSwitch extends StatelessWidget {
  final bool isLogin;
  final VoidCallback onToggle;

  const AuthModeSwitch({
    required this.isLogin,
    required this.onToggle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).auth;
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(15),
      alignment: Alignment.bottomCenter,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            isLogin ? texts.login.noAccount : texts.login.haveAccount,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(width: 10),
          InkWell(
            key: LoginScreenKeys.switchLoginSignupButtonKey,
            onTap: onToggle,
            child: Text(
              isLogin ? texts.login.switchToSignUp : texts.login.switchToSignIn,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
