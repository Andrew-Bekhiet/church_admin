import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:material_ui/material_ui.dart';

/// The school year and the period a points board shows.
class ServantLeaderboardFilters extends StatelessWidget {
  final List<int> studyYears;
  final int? studyYear;
  final LeaderboardPeriod period;
  final ValueChanged<int> onStudyYearSelected;
  final ValueChanged<LeaderboardPeriod> onPeriodSelected;

  const ServantLeaderboardFilters({
    required this.studyYears,
    required this.period,
    required this.onStudyYearSelected,
    required this.onPeriodSelected,
    this.studyYear,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        if (studyYears.isNotEmpty) ...[
          Text(
            texts.notebookClass.leaderboard.studyYear,
            style: textTheme.labelLarge,
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final year in studyYears)
                ChoiceChip(
                  key: ServantLeaderboardFiltersKeys.studyYearFor(year),
                  selected: studyYear == year,
                  label: Text(
                    NotebookItemCatalog.studyYearLabel(
                      texts,
                      year,
                    ),
                  ),
                  onSelected: (_) => onStudyYearSelected(year),
                ),
            ],
          ),
        ],
        Text(
          texts.notebookClass.leaderboard.period,
          style: textTheme.labelLarge,
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final option in LeaderboardPeriod.values)
              ChoiceChip(
                key: ServantLeaderboardFiltersKeys.periodFor(option),
                selected: period == option,
                label: Text(
                  texts.notebookClass.leaderboard.periodChoice(period: option),
                ),
                onSelected: (_) => onPeriodSelected(option),
              ),
          ],
        ),
      ],
    );
  }
}

abstract final class ServantLeaderboardFiltersKeys extends WidgetKeys {
  static Key studyYearFor(int year) =>
      ValueKey((ServantLeaderboardFiltersKeys, #studyYearFor, year));
  static Key periodFor(LeaderboardPeriod period) =>
      ValueKey((ServantLeaderboardFiltersKeys, #periodFor, period));
}
