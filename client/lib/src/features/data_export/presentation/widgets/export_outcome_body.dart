import 'package:material_ui/material_ui.dart';

class ExportOutcomeBody extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String? details;
  final List<Widget> actions;

  const ExportOutcomeBody({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.actions,
    this.details,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData(:colorScheme, :textTheme) = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Icon(icon, size: 80, color: iconColor),
            Text(
              title,
              style: textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            if (details case final details?)
              Text(
                details,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ...actions,
          ],
        ),
      ),
    );
  }
}
