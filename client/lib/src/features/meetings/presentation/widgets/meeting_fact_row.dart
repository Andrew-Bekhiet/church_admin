import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class MeetingFactRow extends StatelessWidget {
  final String label;
  final String value;
  final Widget? icon;

  const MeetingFactRow({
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
        spacing: 8,
        children: [
          if (icon case final icon?)
            IconTheme.merge(
              data: IconThemeData(color: secondaryColor),
              child: icon,
            ),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              children: [
                Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(color: secondaryColor),
                ),
                Text(
                  value,
                  key: MeetingFactRowKeys.value,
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

abstract final class MeetingFactRowKeys extends WidgetKeys {
  static const Key value = ValueKey((MeetingFactRowKeys, #value));
}
