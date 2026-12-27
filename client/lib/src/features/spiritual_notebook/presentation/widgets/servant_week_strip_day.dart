import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/arabic_digits_in_text.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One day of [ServantWeekStrip]: complete, marked in part or not marked.
class ServantWeekStripDay extends StatelessWidget {
  static const double _markRadius = 13;

  final DayRangeItem day;
  final bool isSelected;

  /// A spinner stands in the day's circle.
  final bool isBusy;
  final String? semanticHint;
  final VoidCallback onTap;

  const ServantWeekStripDay({
    required this.day,
    required this.isSelected,
    required this.onTap,
    this.isBusy = false,
    this.semanticHint,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final cairoDay = CairoDay.tryParseWire(day.day);
    final (background, foreground, status) = switch (day) {
      DayRangeItem(complete: true) => (
        notebookColors.success,
        notebookColors.onSuccess,
        texts.notebookDay.weekStrip.complete,
      ),
      DayRangeItem(marked: true) => (
        notebookColors.warning,
        notebookColors.onWarning,
        texts.notebookDay.weekStrip.partlyMarked,
      ),
      _ => (
        colorScheme.surfaceContainerHigh,
        colorScheme.onSurfaceVariant,
        texts.notebookDay.weekStrip.notMarked,
      ),
    };

    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      label: switch (cairoDay) {
        final cairoDay? => texts.notebookDay.weekStrip.daySemantics(
          weekday: texts.notebook.weekday(weekday: cairoDay.weekday),
          day: cairoDay.day,
          status: status,
        ),
        null => texts.notebookDay.weekStrip.semantics(
          day: day.day.leftToRightDate,
          status: status,
        ),
      },
      hint: semanticHint,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: isBusy ? null : onTap,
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
                  if (isBusy)
                    ServantInlineProgress(
                      progressKey: ServantWeekStripDayKeys.progressFor(day.day),
                      dimension: _markRadius * 2,
                      color: isSelected ? colorScheme.onPrimaryContainer : null,
                    )
                  else
                    ExcludeSemantics(
                      child: CircleAvatar(
                        radius: _markRadius,
                        backgroundColor: background,
                        foregroundColor: foreground,
                        child: Icon(
                          day.complete ? Symbols.check : Symbols.remove,
                          size: 15,
                        ),
                      ),
                    ),
                  Text(
                    switch (cairoDay) {
                      final cairoDay? => cairoDay.day.inArabicDigits,
                      null => day.day.withArabicDigits,
                    },
                    key: ServantWeekStripDayKeys.numberFor(day.day),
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

abstract final class ServantWeekStripDayKeys extends WidgetKeys {
  static Key progressFor(String day) =>
      ValueKey((ServantWeekStripDayKeys, #progressFor, day));
  static Key numberFor(String day) =>
      ValueKey((ServantWeekStripDayKeys, #numberFor, day));
}
