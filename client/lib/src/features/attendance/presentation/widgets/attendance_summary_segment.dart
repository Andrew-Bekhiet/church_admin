import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceSummarySegment extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  const AttendanceSummarySegment({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      child: Center(
        child: Text(
          '${count?.inArabicDigits ?? '–'} $label',
          key: AttendanceSummarySegmentKeys.countAndLabel,
          style: theme.textTheme.titleMedium?.copyWith(
            color: selected
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurface,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

abstract final class AttendanceSummarySegmentKeys extends WidgetKeys {
  static const Key countAndLabel = ValueKey(
    (AttendanceSummarySegmentKeys, #countAndLabel),
  );
}
