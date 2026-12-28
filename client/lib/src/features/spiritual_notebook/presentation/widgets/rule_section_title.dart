import 'package:material_ui/material_ui.dart';

class RuleSectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const RuleSectionTitle({required this.title, this.trailing, super.key});

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 8,
    children: [
      Text(
        title,
        style: TextTheme.of(
          context,
        ).titleSmall?.copyWith(fontWeight: FontWeight.w700),
      ),
      ?trailing,
    ],
  );
}
