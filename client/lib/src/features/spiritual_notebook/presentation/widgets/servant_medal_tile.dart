import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_progress_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_light_card_progress_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_art.dart';
import 'package:material_ui/material_ui.dart';

/// One medal in its category's grid: its art, its name, and the day it was
/// earned or how far along it is.
class ServantMedalTile extends StatelessWidget {
  static const double _artSize = 48;

  final Medal medal;
  final VoidCallback onOpen;

  const ServantMedalTile({
    required this.medal,
    required this.onOpen,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final detailStyle = textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final name = medal.nameIn(texts);

    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      label: switch (medal) {
        EarnedMedal(:final grade, :final awardedOn) => [
          texts.notebookMedals.tile.earned(medal: name),
          if (grade != null) texts.notebookMedals.grade(grade: grade),
          if (awardedOn != null)
            texts.notebookMedals.status.earnedOn(date: awardedOn.dayAndMonth),
        ].join(texts.notebook.listSeparator),
        LockedMedal(:final progress) => [
          texts.notebookMedals.tile.locked(medal: name),
          ?progress?.valueOfGoalIn(texts),
        ].join(texts.notebook.listSeparator),
      },
      hint: texts.notebookMedals.tile.openHint,
      child: InkWell(
        key: ServantMedalTileKeys.selfFor(medal.key),
        onTap: onOpen,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 4,
            vertical: 8,
          ),
          child: Column(
            spacing: 6,
            children: [
              ServantMedalArt(
                key: ServantMedalTileKeys.artFor(medal.key),
                medal: medal,
                size: _artSize,
              ),
              Text(
                name,
                key: ServantMedalTileKeys.nameFor(medal.key),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
              switch (medal) {
                EarnedMedal(:final awardedOn?) => Text(
                  awardedOn.dayAndMonth,
                  key: ServantMedalTileKeys.detailFor(medal.key),
                  style: detailStyle,
                ),
                LockedMedal(:final progress?) => Column(
                  spacing: 4,
                  children: [
                    ServantLightCardProgressBar(
                      height: 6,
                      key: ServantMedalTileKeys.barFor(medal.key),
                      value: progress.ratio,
                    ),
                    Text(
                      progress.valueOfGoalIn(texts),
                      key: ServantMedalTileKeys.detailFor(medal.key),
                      style: detailStyle,
                    ),
                  ],
                ),
                EarnedMedal() || LockedMedal() => const SizedBox.shrink(),
              },
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class ServantMedalTileKeys extends WidgetKeys {
  static Key selfFor(String medalKey) =>
      ValueKey((ServantMedalTileKeys, #selfFor, medalKey));

  static Key artFor(String medalKey) =>
      ValueKey((ServantMedalTileKeys, #artFor, medalKey));

  static Key nameFor(String medalKey) =>
      ValueKey((ServantMedalTileKeys, #nameFor, medalKey));

  /// The day it was earned, or «٩ من ٣٠».
  static Key detailFor(String medalKey) =>
      ValueKey((ServantMedalTileKeys, #detailFor, medalKey));

  static Key barFor(String medalKey) =>
      ValueKey((ServantMedalTileKeys, #barFor, medalKey));
}
