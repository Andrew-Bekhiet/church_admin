import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_ui/material_ui.dart';

class PickedBookRow extends StatelessWidget {
  final String name;
  final Key changeKey;
  final VoidCallback onChange;

  const PickedBookRow({
    required this.name,
    required this.changeKey,
    required this.onChange,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(name, style: TextTheme.of(context).titleMedium),
      ),
      TextButton(
        key: changeKey,
        style: TextButton.styleFrom(
          foregroundColor: ColorScheme.of(context).onSurface,
        ),
        onPressed: onChange,
        child: Text(Translations.of(context).notebook.actions.change),
      ),
    ],
  );
}
