import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_leaderboard_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_leaderboard_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_data.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_rules.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_skeleton_shape.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_leaderboard_board.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_leaderboard_filters.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «الترتيب»: the points board of a school year.
class ServantLeaderboardScreen extends ConsumerStatefulWidget {
  /// The cohort it was opened from; its school year is shown first.
  final CoreCohort cohort;

  final VoidCallback onOwnYearDisabled;

  const ServantLeaderboardScreen({
    required this.cohort,
    required this.onOwnYearDisabled,
    super.key,
  });

  @override
  ConsumerState<ServantLeaderboardScreen> createState() =>
      _ServantLeaderboardScreenState();
}

class _ServantLeaderboardScreenState
    extends ConsumerState<ServantLeaderboardScreen> {
  late final ServantLeaderboardCubit _cubit = ServantLeaderboardCubit(
    studyYear: widget.cohort.studyYear,
    supervisionApi: ref.read(coreSupervisionApiProvider),
    personResolver: ref.read(personDirectoryResolverProvider),
    featureFlags: ref.read(featureFlagsRepoProvider),
  );

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookClass;
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ServantLeaderboardCubit, ServantLeaderboardState>(
        listenWhen: (_, current) =>
            current is ServantLeaderboardFeatureDisabled &&
            current.studyYear == widget.cohort.studyYear,
        listener: (_, _) => widget.onOwnYearDisabled(),
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: Text(texts.leaderboard.title),
            actions: [
              if (state case ServantLeaderboardLoaded(
                data: LeaderboardData(:final rules?),
              ))
                IconButton(
                  key: ServantLeaderboardScreenKeys.rulesButton,
                  tooltip: texts.leaderboard.howItCounts,
                  icon: const Icon(Symbols.help_outline),
                  onPressed: () => _showRulesSheet(context, rules),
                ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: _cubit.load,
            child: ListView(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                top: 12,
                end: 16,
                bottom: 24,
              ),
              children: [
                ServantLeaderboardFilters(
                  studyYears: state.studyYears,
                  studyYear: state.studyYear,
                  period: state.period,
                  onStudyYearSelected: (year) =>
                      unawaited(_cubit.load(studyYear: year)),
                  onPeriodSelected: (period) =>
                      unawaited(_cubit.load(period: period)),
                ),
                const SizedBox(height: 16),
                AnimatedSwitcher(
                  duration: switchDuration,
                  switchInCurve: Easing.standard,
                  switchOutCurve: Easing.standard,
                  child: switch (state) {
                    ServantLeaderboardLoading() => const NotebookSkeleton(
                      key: ServantLeaderboardScreenKeys.loading,
                      shape: NotebookSkeletonShape.rows,
                    ),
                    ServantLeaderboardComingSoon() =>
                      CoreStatusView.followUpComingSoon(
                        key: ServantLeaderboardScreenKeys.comingSoon,
                      ),
                    ServantLeaderboardFeatureDisabled() => CoreStatusView(
                      key: ServantLeaderboardScreenKeys.featureDisabled,
                      icon: Symbols.trophy,
                      title: texts.leaderboard.offTitle,
                      subtitle: texts.leaderboard.offHint,
                    ),
                    ServantLeaderboardLoadFailed(:final error) =>
                      CoreStatusView.retryableError(
                        key: ServantLeaderboardScreenKeys.loadFailed,
                        title: texts.leaderboard.loadFailed,
                        message: error.userMessage,
                        onRetry: () => unawaited(_cubit.load()),
                      ),
                    ServantLeaderboardLoaded(:final data)
                        when data.items.isEmpty =>
                      CoreStatusView(
                        key: ServantLeaderboardScreenKeys.empty,
                        icon: Symbols.trophy,
                        title: texts.leaderboard.emptyTitle,
                        subtitle: texts.leaderboard.emptyHint,
                      ),
                    ServantLeaderboardLoaded(:final data, :final directory) =>
                      ServantLeaderboardBoard(
                        key: ServantLeaderboardScreenKeys.board,
                        data: data,
                        onEntryTap: (entry) =>
                            _showPartsSheet(context, entry, directory),
                      ),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showRulesSheet(BuildContext context, LeaderboardRules rules) {
    final texts = Translations.of(context).notebookClass;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsetsDirectional.only(
          start: 20,
          top: 4,
          end: 20,
          bottom: 28,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Text(
              texts.leaderboard.howItCounts,
              style: TextTheme.of(context).titleLarge,
            ),
            ListTile(
              leading: const Icon(Symbols.check_circle),
              title: Text(texts.leaderboard.completeItem),
              trailing: Text(
                texts.leaderboard.points(points: rules.mark),
              ),
            ),
            ListTile(
              leading: const Icon(Symbols.wb_sunny),
              title: Text(texts.leaderboard.completeDay),
              trailing: Text(
                texts.leaderboard.points(
                  points: rules.completeDay,
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Symbols.menu_book),
              title: Text(texts.leaderboard.finishedBook),
              trailing: Text(
                texts.leaderboard.points(
                  points: rules.finishedBook,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPartsSheet(
    BuildContext context,
    LeaderboardEntry entry,
    Map<String, ResolvedPersonInfo> directory,
  ) {
    final texts = Translations.of(context).notebookClass;

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsetsDirectional.only(
          start: 20,
          top: 4,
          end: 20,
          bottom: 28,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Text(entry.name, style: TextTheme.of(sheetContext).titleLarge),
            ListTile(
              title: Text(
                texts.leaderboard.items(
                  count: entry.parts.itemsDone,
                ),
              ),
              trailing: Text(
                texts.leaderboard.points(
                  points: entry.parts.itemsPoints,
                ),
              ),
            ),
            ListTile(
              title: Text(
                texts.leaderboard.completeDays(
                  count: entry.parts.completeDays,
                ),
              ),
              trailing: Text(
                texts.leaderboard.points(
                  points: entry.parts.completeDaysPoints,
                ),
              ),
            ),
            ListTile(
              title: Text(
                texts.leaderboard.books(
                  count: entry.parts.books,
                ),
              ),
              trailing: Text(
                texts.leaderboard.points(
                  points: entry.parts.booksPoints,
                ),
              ),
            ),
            if (entry.personRef case final ref?)
              FilledButton(
                key: ServantLeaderboardScreenKeys.openMemberButton,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  unawaited(
                    ServantMemberLookupRoute(
                      person:
                          directory[ref] ?? ResolvedPersonInfo.unresolved(ref),
                    ).push(sheetContext),
                  );
                },
                child: Text(texts.leaderboard.openMember),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}

abstract final class ServantLeaderboardScreenKeys extends WidgetKeys {
  static const Key rulesButton = ValueKey(
    (ServantLeaderboardScreenKeys, #rulesButton),
  );
  static const Key loading = ValueKey((ServantLeaderboardScreenKeys, #loading));
  static const Key comingSoon = ValueKey(
    (ServantLeaderboardScreenKeys, #comingSoon),
  );
  static const Key featureDisabled = ValueKey(
    (ServantLeaderboardScreenKeys, #featureDisabled),
  );
  static const Key loadFailed = ValueKey(
    (ServantLeaderboardScreenKeys, #loadFailed),
  );
  static const Key empty = ValueKey((ServantLeaderboardScreenKeys, #empty));
  static const Key board = ValueKey((ServantLeaderboardScreenKeys, #board));
  static const Key openMemberButton = ValueKey(
    (ServantLeaderboardScreenKeys, #openMemberButton),
  );
}
