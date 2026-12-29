import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_water_drop.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «مية النهارده»: the drops that water the tree on a day, filled once done.
class ServantWaterToday extends StatelessWidget {
  static const double _minDropHeight = 84;
  static const double _dropBorderRadius = 16;
  static const double _dropIconSize = 26;

  /// The day's drops, three in the servant program (باكر، الكتاب، النوم);
  /// a rule may leave a weekday fewer.
  final List<ServantWaterDrop> drops;

  /// Called with the tapped drop's index; null shows the drops read-only.
  final ValueChanged<int>? onTap;

  /// Names the day the drops belong to: «مية امبارح» for yesterday's.
  final String? title;

  const ServantWaterToday({
    required this.drops,
    this.title,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final doneCount = drops.where((drop) => drop.done).length;
    final countText =
        '${doneCount.inArabicDigits}/${drops.length.inArabicDigits}';
    final tapCallback = onTap;
    final isInteractive = tapCallback != null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 8,
          children: [
            Text(
              title ?? Translations.of(context).notebookDay.water.titleToday,
              key: ServantWaterTodayKeys.title,
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              countText,
              key: ServantWaterTodayKeys.count,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            for (final (index, drop) in drops.indexed)
              Expanded(
                child: Semantics(
                  key: ServantWaterTodayKeys.dropFor(index),
                  container: true,
                  button: isInteractive,
                  toggled: drop.done,
                  label: _dropSemanticLabel(drop),
                  child: Material(
                    key: ServantWaterTodayKeys.dropSurfaceFor(index),
                    color: drop.done
                        ? notebookColors.waterContainer
                        : colorScheme.surfaceContainerLowest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(_dropBorderRadius),
                      side: drop.done
                          ? BorderSide.none
                          : BorderSide(color: colorScheme.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: tapCallback == null
                          ? null
                          : () => tapCallback(index),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: _minDropHeight,
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 8,
                            vertical: 10,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 4,
                            children: [
                              ExcludeSemantics(
                                child: Icon(
                                  Symbols.water_drop,
                                  key: ServantWaterTodayKeys.dropIconFor(index),
                                  size: _dropIconSize,
                                  fill: drop.done ? 1 : 0,
                                  color: drop.done
                                      ? notebookColors.water
                                      : colorScheme.onSurfaceVariant,
                                ),
                              ),
                              Text(
                                drop.label,
                                key: ServantWaterTodayKeys.dropLabelFor(index),
                                style: textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: drop.done
                                      ? notebookColors.onWaterContainer
                                      : colorScheme.onSurfaceVariant,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (drop.sublabel case final sublabel?
                                  when sublabel.isNotEmpty)
                                Text(
                                  sublabel,
                                  key: ServantWaterTodayKeys.dropSublabelFor(
                                    index,
                                  ),
                                  style: textTheme.labelSmall?.copyWith(
                                    color: drop.done
                                        ? notebookColors.onWaterContainer
                                        : colorScheme.onSurfaceVariant,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  String _dropSemanticLabel(ServantWaterDrop drop) {
    final text = switch (drop.sublabel) {
      final sublabel? when sublabel.isNotEmpty => '${drop.label} $sublabel',
      _ => drop.label,
    };
    final status = drop.done
        ? t.notebookDay.water.full
        : t.notebookDay.water.notFull;

    return '$text: $status';
  }
}

abstract final class ServantWaterTodayKeys extends WidgetKeys {
  static const Key title = ValueKey((ServantWaterTodayKeys, #title));
  static const Key count = ValueKey((ServantWaterTodayKeys, #count));
  static Key dropFor(int index) =>
      ValueKey((ServantWaterTodayKeys, #dropFor, index));
  static Key dropSurfaceFor(int index) =>
      ValueKey((ServantWaterTodayKeys, #dropSurfaceFor, index));
  static Key dropIconFor(int index) =>
      ValueKey((ServantWaterTodayKeys, #dropIconFor, index));
  static Key dropLabelFor(int index) =>
      ValueKey((ServantWaterTodayKeys, #dropLabelFor, index));
  static Key dropSublabelFor(int index) =>
      ValueKey((ServantWaterTodayKeys, #dropSublabelFor, index));
}
