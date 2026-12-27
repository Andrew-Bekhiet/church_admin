import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:material_ui/material_ui.dart';

class ServantSevenDayStrip extends StatelessWidget {
  static const int dayCount = 7;
  static const int _todayIndex = dayCount - 1;
  static const double _cellDiameter = 14;
  static const double _daySpacing = 6;
  static const double _ringPadding = 2;
  static const double _ringWidth = 2;
  static const double _outlineWidth = 1.5;

  final List<bool> days;

  const ServantSevenDayStrip({required this.days, super.key})
    : assert(days.length == dayCount, 'days must have length $dayCount');

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final completedCount = days.where((complete) => complete).length;

    return Semantics(
      key: ServantSevenDayStripKeys.self,
      container: true,
      excludeSemantics: true,
      label: Translations.of(context).notebookClass.lastSevenDays.semantics(
        count: completedCount.inArabicDigits,
        days: dayCount.inArabicDigits,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _daySpacing,
        children: days.indexed.map((entry) {
          final (index, isComplete) = entry;
          final cell = DecoratedBox(
            key: ServantSevenDayStripKeys.cellFor(index),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isComplete ? notebookColors.success : null,
              border: isComplete
                  ? null
                  : Border.all(
                      color: colorScheme.outline,
                      width: _outlineWidth,
                    ),
            ),
            child: const SizedBox.square(dimension: _cellDiameter),
          );

          if (index == _todayIndex) {
            return DecoratedBox(
              key: ServantSevenDayStripKeys.todayRing,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isComplete
                      ? notebookColors.success
                      : colorScheme.primary,
                  width: _ringWidth,
                ),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.all(_ringPadding),
                child: cell,
              ),
            );
          }

          return Padding(
            padding: const EdgeInsetsDirectional.all(_ringPadding + _ringWidth),
            child: cell,
          );
        }).toList(),
      ),
    );
  }
}

abstract final class ServantSevenDayStripKeys extends WidgetKeys {
  static const Key self = ValueKey((ServantSevenDayStripKeys, #self));
  static const Key todayRing = ValueKey((ServantSevenDayStripKeys, #todayRing));
  static Key cellFor(int index) =>
      ValueKey((ServantSevenDayStripKeys, #cellFor, index));
}
