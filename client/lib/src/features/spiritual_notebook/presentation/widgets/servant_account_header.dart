import 'package:church_admin/src/features/spiritual_notebook/utils/first_letter.dart';
import 'package:material_ui/material_ui.dart';

/// The servant's initial and name at the top of his account.
class ServantAccountHeader extends StatelessWidget {
  static const String _fallbackInitial = 'خ';

  final String displayName;

  const ServantAccountHeader({required this.displayName, super.key});

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);

    return Row(
      spacing: 12,
      children: [
        ExcludeSemantics(
          child: CircleAvatar(
            radius: 26,
            backgroundColor: colorScheme.primaryContainer,
            foregroundColor: colorScheme.onPrimaryContainer,
            child: Text(
              displayName.firstLetter ?? _fallbackInitial,
              style: textTheme.titleLarge,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'حساب خادم في النوتة الروحية',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
