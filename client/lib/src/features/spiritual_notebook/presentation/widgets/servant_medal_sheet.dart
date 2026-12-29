import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/locked_medal_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_progress_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_light_card_progress_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_art.dart';
import 'package:material_ui/material_ui.dart';

/// A medal's details, from its tile: its art, name and grade, what earns
/// it, and the day it was earned or how far along it is.
class ServantMedalSheet extends StatelessWidget {
  static const double _artSize = 96;

  static Future<void> show(BuildContext context, {required Medal medal}) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => ServantMedalSheet(medal: medal),
      );

  final Medal medal;

  const ServantMedalSheet({required this.medal, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final medal = this.medal;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.only(
          start: 20,
          end: 20,
          bottom: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Center(
              child: ServantMedalArt(
                key: ServantMedalSheetKeys.art,
                medal: medal,
                size: _artSize,
              ),
            ),
            Text(
              medal.nameIn(texts),
              key: ServantMedalSheetKeys.name,
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (medal.grade case final grade?)
              Text(
                texts.notebookMedals.grade(grade: grade),
                key: ServantMedalSheetKeys.grade,
                textAlign: TextAlign.center,
                style: textTheme.titleSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            Card.outlined(
              color: colorScheme.surfaceContainerLowest,
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 6,
                  children: [
                    Text(
                      texts.notebookMedals.sheet.howToEarn,
                      style: textTheme.labelLarge?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      medal.earnedByIn(texts),
                      key: ServantMedalSheetKeys.earnedBy,
                      style: textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            switch (medal) {
              EarnedMedal(:final awardedOn?) => Text(
                texts.notebookMedals.status.earnedOn(
                  date: awardedOn.dayAndMonth,
                ),
                key: ServantMedalSheetKeys.awardedOn,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium,
              ),
              LockedMedal(:final progress?) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Text(
                    [
                      texts.notebookMedals.status.soFar(
                        progress: progress.valueOfGoalIn(texts),
                      ),
                      if (medal.remainingIn(texts) case final left?)
                        texts.notebookMedals.status.left(amount: left),
                    ].join(texts.notebook.listSeparator),
                    key: ServantMedalSheetKeys.progress,
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium,
                  ),
                  ServantLightCardProgressBar(
                    key: ServantMedalSheetKeys.bar,
                    value: progress.ratio,
                  ),
                ],
              ),
              EarnedMedal() || LockedMedal() => const SizedBox.shrink(),
            },
          ],
        ),
      ),
    );
  }
}

abstract final class ServantMedalSheetKeys extends WidgetKeys {
  static const Key art = ValueKey((ServantMedalSheetKeys, #art));
  static const Key name = ValueKey((ServantMedalSheetKeys, #name));
  static const Key grade = ValueKey((ServantMedalSheetKeys, #grade));
  static const Key earnedBy = ValueKey((ServantMedalSheetKeys, #earnedBy));
  static const Key awardedOn = ValueKey((ServantMedalSheetKeys, #awardedOn));
  static const Key progress = ValueKey((ServantMedalSheetKeys, #progress));
  static const Key bar = ValueKey((ServantMedalSheetKeys, #bar));
}
