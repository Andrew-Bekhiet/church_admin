import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/locked_medal_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_collection_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_light_card_progress_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_art.dart';
import 'package:material_ui/material_ui.dart';

/// The top of the medals page: the last medal earned, how many of all, and
/// the next one with what is left to it.
class ServantMedalsSummaryCard extends StatelessWidget {
  static const double _artSize = 64;

  final MedalCollection medals;

  const ServantMedalsSummaryCard({required this.medals, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final lastEarned = medals.lastEarned;
    final next = medals.next;

    return Card.outlined(
      color: colorScheme.surfaceContainerLowest,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(16),
        child: Row(
          spacing: 14,
          children: [
            ServantMedalArt(
              key: ServantMedalsSummaryCardKeys.art,
              medal: lastEarned,
              size: _artSize,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [
                  Text(
                    medals.countIn(texts),
                    key: ServantMedalsSummaryCardKeys.count,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (lastEarned != null)
                    Text(
                      [
                        texts.notebookMedals.collection.lastEarned(
                          medal: lastEarned.nameIn(texts),
                        ),
                        ?lastEarned.awardedOn?.dayAndMonth,
                      ].join(texts.notebook.listSeparator),
                      key: ServantMedalsSummaryCardKeys.lastEarned,
                      style: textTheme.bodyMedium,
                    )
                  else
                    Text(
                      texts.notebookMedals.collection.noneEarned,
                      key: ServantMedalsSummaryCardKeys.noneEarned,
                      style: textTheme.bodyMedium,
                    ),
                  if (next != null) ...[
                    Text(
                      [
                        texts.notebookMedals.collection.next(
                          medal: next.nameIn(texts),
                        ),
                        if (next.remainingIn(texts) case final left?)
                          texts.notebookMedals.status.left(amount: left),
                      ].join(' · '),
                      key: ServantMedalsSummaryCardKeys.next,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (next.progress case final progress?)
                      ServantLightCardProgressBar(
                        key: ServantMedalsSummaryCardKeys.nextBar,
                        value: progress.ratio,
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class ServantMedalsSummaryCardKeys extends WidgetKeys {
  static const Key art = ValueKey((ServantMedalsSummaryCardKeys, #art));
  static const Key count = ValueKey((ServantMedalsSummaryCardKeys, #count));
  static const Key lastEarned = ValueKey(
    (ServantMedalsSummaryCardKeys, #lastEarned),
  );
  static const Key noneEarned = ValueKey(
    (ServantMedalsSummaryCardKeys, #noneEarned),
  );
  static const Key next = ValueKey((ServantMedalsSummaryCardKeys, #next));
  static const Key nextBar = ValueKey((ServantMedalsSummaryCardKeys, #nextBar));
}
