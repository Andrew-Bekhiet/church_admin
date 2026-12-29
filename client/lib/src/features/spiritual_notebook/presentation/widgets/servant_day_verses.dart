import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_prayer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_prayer_buttons.dart';
import 'package:material_ui/material_ui.dart';

class ServantDayVerses extends StatelessWidget {
  final List<DayItem> items;

  final String dayName;

  final ValueChanged<DayItem>? onToggle;

  const ServantDayVerses({
    required this.items,
    required this.dayName,
    required this.onToggle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
    final mutedStyle = textTheme.bodySmall?.copyWith(
      color: ColorScheme.of(context).onSurfaceVariant,
    );
    final toggle = onToggle;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(
          texts.notebookVerses.ofDay(day: dayName),
          style: textTheme.titleMedium,
        ),
        for (final item in items)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Text(
                item.nameIn(texts),
                key: ServantDayVersesKeys.versesFor(item.key),
                style: textTheme.titleSmall,
              ),
              if (item.verses?.message case final message?)
                Text(
                  message,
                  key: ServantDayVersesKeys.messageFor(item.key),
                  style: textTheme.bodyMedium,
                ),
              if (item.cohortSourceBriefIn(texts) case final note?)
                Text(
                  note,
                  key: ServantDayVersesKeys.noteFor(item.key),
                  style: mutedStyle,
                ),
              ServantPrayerButtons(
                title: null,
                markedStyle: SpiritualNotebookColors.of(context)
                    .submitButtonStyle,
                unmarkedColor: ColorScheme.of(context).onSurface,
                prayers: [
                  ServantPrayer(
                    id: item.key,
                    label: texts.notebookVerses.read,
                    done: item.isCompleted,
                  ),
                ],
                onToggle: toggle == null ? null : (_) => toggle(item),
              ),
            ],
          ),
      ],
    );
  }
}

abstract final class ServantDayVersesKeys extends WidgetKeys {
  static Key versesFor(String itemKey) =>
      ValueKey((ServantDayVersesKeys, #versesFor, itemKey));
  static Key messageFor(String itemKey) =>
      ValueKey((ServantDayVersesKeys, #messageFor, itemKey));
  static Key noteFor(String itemKey) =>
      ValueKey((ServantDayVersesKeys, #noteFor, itemKey));
}
