import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_class_tab.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cohort_summary_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_members_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_coming_soon_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card_row.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «المتابعة»: the members of the cohort and what needs the servant, or
/// «قريبا» while follow-up is off.
class ServantCohortContent extends StatelessWidget {
  // The size a button gives its icon.
  static const double _iconSize = 18;

  final CoreCohort cohort;
  final ServantCohortState state;
  final Future<void> Function() onRefresh;
  final ValueChanged<ServantCohortFilter> onFilterSelected;
  final ValueChanged<ResolvedPersonInfo> onMemberTap;

  /// Null hides «شجّع المحتاجين».
  final VoidCallback? onEncourageAll;
  final VoidCallback? onOpenLeaderboard;

  const ServantCohortContent({
    required this.cohort,
    required this.state,
    required this.onRefresh,
    required this.onFilterSelected,
    required this.onMemberTap,
    this.onEncourageAll,
    this.onOpenLeaderboard,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;
    final loaded = switch (state) {
      final ServantCohortLoaded loaded => loaded,
      _ => null,
    };
    final summary = loaded?.summary;
    final filter = loaded?.filter ?? ServantCohortFilter.all;
    final isComingSoon = state is ServantCohortComingSoon;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 24,
        ),
        children: [
          if (!isComingSoon) ...[
            if (state case ServantCohortLoaded(:final summary))
              ServantStatCardRow(
                cards: [
                  ServantStatCard(
                    key: ServantCohortContentKeys.statCompletedToday,
                    value: texts.notebook.valueOfGoal(
                      value: summary.completedTodayCount,
                      goal: summary.linkedCount,
                    ),
                    label: texts.notebookClass.followUp.completedToday,
                  ),
                  ServantStatCard(
                    key: ServantCohortContentKeys.statNeedsFollowUp,
                    value: summary.needsEncouragementCount.inArabicDigits,
                    label: texts.notebookClass.followUp.needsFollowUp,
                    semanticHint:
                        texts.notebookClass.followUp.needsFollowUpHint,
                    onTap: () =>
                        onFilterSelected(ServantCohortFilter.needsFollowUp),
                  ),
                  ServantStatCard(
                    key: ServantCohortContentKeys.statThirsty,
                    value: summary.thirstyCount.inArabicDigits,
                    label: texts.notebookClass.followUp.thirsty,
                    semanticHint: texts.notebookClass.followUp.thirstyHint,
                    onTap: () => onFilterSelected(ServantCohortFilter.thirsty),
                  ),
                ],
              )
            else if (state is ServantCohortLoading)
              // The list's skeleton below already says it is loading.
              const ExcludeSemantics(
                child: NotebookSkeleton(
                  key: ServantCohortContentKeys.figuresLoading,
                  shape: NotebookSkeletonShape.figures,
                ),
              ),
            if (onEncourageAll case final encourageAll?) ...[
              const SizedBox(height: 12),
              FilledButton.icon(
                key: ServantCohortContentKeys.encourageAllButton,
                style: FilledButton.styleFrom(
                  backgroundColor: notebookColors.warning,
                  foregroundColor: notebookColors.onWarning,
                ),
                onPressed: state is ServantCohortEncouraging
                    ? null
                    : encourageAll,
                icon: state is ServantCohortEncouraging
                    ? const ServantInlineProgress(
                        progressKey:
                            ServantCohortContentKeys.encourageAllProgress,
                        dimension: _iconSize,
                      )
                    : const Icon(Symbols.favorite),
                label: Text(
                  texts.notebookClass.followUp.encourageAll(
                    count: summary?.needsEncouragementCount ?? 0,
                  ),
                ),
              ),
            ],
            if (!cohort.isServantsCohort && onOpenLeaderboard != null) ...[
              const SizedBox(height: 12),
              Card.outlined(
                key: ServantCohortContentKeys.leaderboardCard,
                color: colorScheme.surfaceContainerLowest,
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: notebookColors.warningContainer,
                    foregroundColor: notebookColors.onWarningContainer,
                    child: const Icon(Symbols.trophy),
                  ),
                  title: Text(texts.notebookClass.leaderboard.title),
                  subtitle: Text(texts.notebookClass.followUp.leaderboardHint),
                  trailing: const Icon(Symbols.chevron_forward),
                  onTap: onOpenLeaderboard,
                ),
              ),
            ],
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  for (final option in ServantCohortFilter.values)
                    FilterChip(
                      key: ServantCohortContentKeys.filterChipFor(option),
                      selected: filter == option,
                      label: Text(
                        texts.notebookClass.followUp.filter(filter: option),
                      ),
                      onSelected: (_) => onFilterSelected(option),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: switch (state) {
              ServantCohortComingSoon() => ServantComingSoonCard(
                key: ServantCohortContentKeys.comingSoon,
                title: texts.notebookClass.tab(tab: ServantClassTab.followUp),
                child: Card.outlined(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Text(
                          texts.notebookClass.followUp.comingSoonTitle,
                          style: textTheme.titleMedium,
                        ),
                        Text(
                          texts.notebookClass.followUp.comingSoonHint,
                          style: textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ServantCohortLoading() => const NotebookSkeleton(
                key: ServantCohortContentKeys.loading,
                shape: NotebookSkeletonShape.rows,
              ),
              ServantCohortLoadFailed(:final error) =>
                CoreStatusView.retryableError(
                  key: ServantCohortContentKeys.loadFailed,
                  title: texts.notebookClass.followUp.loadFailed,
                  message: error.userMessage,
                  onRetry: onRefresh,
                ),
              final ServantCohortLoaded loaded
                  when loaded.filteredMembers.isEmpty =>
                CoreStatusView(
                  key: ServantCohortContentKeys.emptyFor(loaded.filter),
                  icon: Symbols.person_search,
                  title: texts.notebookClass.followUp.emptyTitle,
                  subtitle: texts.notebookClass.followUp.emptyHint,
                ),
              final ServantCohortLoaded loaded => ServantCohortMembersCard(
                key: ServantCohortContentKeys.memberListFor(loaded.filter),
                members: loaded.filteredMembers,
                personOf: loaded.personOf,
                thirstyForOf: (member) =>
                    loaded.summary.thirstyForIn(texts, member: member),
                onMemberTap: onMemberTap,
              ),
            },
          ),
        ],
      ),
    );
  }
}

abstract final class ServantCohortContentKeys extends WidgetKeys {
  static const Key statCompletedToday = ValueKey(
    (ServantCohortContentKeys, #statCompletedToday),
  );
  static const Key statNeedsFollowUp = ValueKey(
    (ServantCohortContentKeys, #statNeedsFollowUp),
  );
  static const Key statThirsty = ValueKey(
    (ServantCohortContentKeys, #statThirsty),
  );
  static const Key encourageAllButton = ValueKey(
    (ServantCohortContentKeys, #encourageAllButton),
  );
  static const Key encourageAllProgress = ValueKey(
    (ServantCohortContentKeys, #encourageAllProgress),
  );
  static const Key leaderboardCard = ValueKey(
    (ServantCohortContentKeys, #leaderboardCard),
  );
  static const Key comingSoon = ValueKey(
    (ServantCohortContentKeys, #comingSoon),
  );
  static const Key figuresLoading = ValueKey(
    (ServantCohortContentKeys, #figuresLoading),
  );
  static const Key loading = ValueKey((ServantCohortContentKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantCohortContentKeys, #loadFailed),
  );

  static Key filterChipFor(ServantCohortFilter filter) =>
      ValueKey((ServantCohortContentKeys, #filterChipFor, filter));
  static Key emptyFor(ServantCohortFilter filter) =>
      ValueKey((ServantCohortContentKeys, #emptyFor, filter));
  static Key memberListFor(ServantCohortFilter filter) =>
      ValueKey((ServantCohortContentKeys, #memberListFor, filter));
}
