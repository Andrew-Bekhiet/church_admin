import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

/// Looks like the calendar package's own dialog buttons, which take no key.
class CalendarDialogAction extends StatelessWidget {
  final String label;

  const CalendarDialogAction({required this.label, super.key});

  @override
  Widget build(BuildContext context) => Text(
    label.toUpperCase(),
    style: TextTheme.of(context).labelLarge?.copyWith(
      color: ColorScheme.of(context).primary,
      fontWeight: FontWeight.w700,
    ),
  );
}

abstract final class CalendarDialogActionKeys extends WidgetKeys {
  static const Key confirm = ValueKey((CalendarDialogActionKeys, #confirm));
  static const Key cancel = ValueKey((CalendarDialogActionKeys, #cancel));
}
