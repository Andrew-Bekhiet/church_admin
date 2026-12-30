import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class MeetingFact extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;

  const MeetingFact({
    required this.label,
    required this.value,
    this.icon,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = TextTheme.of(context);
    final secondaryColor = ColorScheme.of(context).onSurfaceVariant;

    return MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          if (icon case final icon?) Icon(icon, color: secondaryColor),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(color: secondaryColor),
                ),
                Text(
                  value,
                  key: MeetingFactKeys.value,
                  style: textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

abstract final class MeetingFactKeys extends WidgetKeys {
  static const Key value = ValueKey((MeetingFactKeys, #value));
}
