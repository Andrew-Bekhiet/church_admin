import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceGroupHeader extends StatelessWidget {
  final String groupName;
  final int? presentCount;
  final int? absentCount;
  final int totalCount;
  final bool collapsed;
  final VoidCallback? onTap;

  const AttendanceGroupHeader({
    required this.groupName,
    required this.presentCount,
    required this.absentCount,
    this.totalCount = 0,
    this.collapsed = false,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).attendance.groupHeader;
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            spacing: 8,
            children: [
              AnimatedRotation(
                turns: collapsed ? 0.25 : 0,
                duration: const Duration(milliseconds: 200),
                child: const Icon(Icons.expand_more, size: 20),
              ),
              Expanded(
                child: Text(groupName, style: theme.textTheme.titleSmall),
              ),
              Text(
                switch ((presentCount, absentCount)) {
                  (final present?, final absent?) => texts.counts(
                    present: present,
                    absent: absent,
                    total: totalCount,
                  ),
                  _ => texts.countsBeforeRecordsArrive(total: totalCount),
                },
                key: AttendanceGroupHeaderKeys.counts,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class AttendanceGroupHeaderKeys extends WidgetKeys {
  static const Key counts = ValueKey((AttendanceGroupHeaderKeys, #counts));
}
