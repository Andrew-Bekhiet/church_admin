import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

class TurnOffRefusal extends StatelessWidget {
  const TurnOffRefusal({super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      Translations.of(context).meetings.editAutoAttendance.turnOffRefusal,
      style: TextTheme.of(
        context,
      ).bodyMedium?.copyWith(color: ColorScheme.of(context).onSurfaceVariant),
    );
  }
}
