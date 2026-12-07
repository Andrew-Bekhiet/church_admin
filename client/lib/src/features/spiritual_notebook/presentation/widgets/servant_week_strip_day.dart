import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One day of [ServantWeekStrip]: complete, marked in part or not marked.
class ServantWeekStripDay extends StatelessWidget {
  static const int _wireDayLength = 10;
  static const int _dayOfMonthStart = 8;

  final DayRangeItem day;
  final bool isSelected;
  final String? semanticHint;
  final VoidCallback onTap;

  const ServantWeekStripDay({
    required this.day,
    required this.isSelected,
    required this.onTap,
    this.semanticHint,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final (background, foreground, status) = switch (day) {
      DayRangeItem(complete: true) => (
        notebookColors.success,
        notebookColors.onSuccess,
        'مكتمل',
      ),
      DayRangeItem(marked: true) => (
        notebookColors.warning,
        notebookColors.onWarning,
        'معلّم جزئياً',
      ),
      _ => (
        colorScheme.surfaceContainerHigh,
        colorScheme.onSurfaceVariant,
        'غير معلّم',
      ),
    };

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: 'يوم ${day.day}: $status',
      hint: semanticHint,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isSelected ? colorScheme.primaryContainer : null,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 4,
                children: [
                  ExcludeSemantics(
                    child: CircleAvatar(
                      radius: 13,
                      backgroundColor: background,
                      foregroundColor: foreground,
                      child: Icon(
                        day.complete ? Symbols.check : Symbols.remove,
                        size: 15,
                      ),
                    ),
                  ),
                  Text(
                    day.day.length >= _wireDayLength
                        ? day.day.substring(_dayOfMonthStart)
                        : day.day,
                    style: TextTheme.of(context).labelSmall,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
