import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

class LoginTitle extends StatelessWidget {
  const LoginTitle();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            Translations.of(context).auth.login.churchTitle,
            style: theme.textTheme.displayMedium?.copyWith(
              color: theme.textTheme.displayMedium?.color?.withValues(
                alpha: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
