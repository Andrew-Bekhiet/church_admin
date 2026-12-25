import 'package:material_ui/material_ui.dart';

class RuleSectionTitle extends StatelessWidget {
  final String title;

  const RuleSectionTitle({required this.title, super.key});

  @override
  Widget build(BuildContext context) => Text(
    title,
    style: TextTheme.of(
      context,
    ).titleSmall?.copyWith(fontWeight: FontWeight.w700),
  );
}
