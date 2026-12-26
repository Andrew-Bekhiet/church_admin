import 'package:material_ui/material_ui.dart';

class AttendanceExportFilterSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> chips;

  const AttendanceExportFilterSection({
    required this.icon,
    required this.title,
    required this.chips,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Row(
          spacing: 8,
          children: [
            Icon(icon, color: ColorScheme.of(context).onSurfaceVariant),
            Expanded(
              child: Text(title, style: TextTheme.of(context).titleMedium),
            ),
          ],
        ),
        Wrap(spacing: 8, runSpacing: 4, children: chips),
      ],
    );
  }
}
