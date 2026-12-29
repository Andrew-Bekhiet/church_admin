import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_leaderboard_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/encouragement_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/opens_one_page_at_a_time.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/selected_cohort_while_shown.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// «المتابعة»: the selected cohort's members as the Core follows them. It reads
/// them only while it is shown, as each read is logged for every member, and
/// reads nothing while follow-up is off.
class ServantCohortFollowUpView extends ConsumerStatefulWidget {
  final CoreCohort cohort;

  /// Told each summary it loads, for the header's member count.
  final ValueChanged<CohortSummary> onSummaryLoaded;

  const ServantCohortFollowUpView({
    required this.cohort,
    required this.onSummaryLoaded,
    super.key,
  });

  @override
  ConsumerState<ServantCohortFollowUpView> createState() =>
      _ServantCohortFollowUpViewState();
}

class _ServantCohortFollowUpViewState
    extends ConsumerState<ServantCohortFollowUpView>
    with OpensOnePageAtATime {
  late final ServantCohortCubit _cubit = ServantCohortCubit(
    supervisionApi: ref.read(coreSupervisionApiProvider),
    personResolver: ref.read(personDirectoryResolverProvider),
    featureFlags: ref.read(featureFlagsRepoProvider),
  );

  // Cohorts whose points board answered 403 `feature_disabled`: their board
  // card is hidden.
  final Set<String> _cohortsWithBoardOff = {};
  bool _isSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _cubit.followCohorts(
      context.read<SpiritualNotebookBootstrapCubit>().selectedCohortWhileShown,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cohort = widget.cohort;

    return BlocProvider.value(
      value: _cubit,
      child: BlocConsumer<ServantCohortCubit, ServantCohortState>(
        listener: _reportOutcome,
        builder: (context, state) => ServantCohortContent(
          cohort: cohort,
          state: state,
          onRefresh: () => _cubit.loadCohort(cohort),
          onFilterSelected: _cubit.setFilter,
          onMemberTap: (person) => unawaited(
            openPageUnlessOneIsOpen(
              () => ServantMemberRoute(
                cohort: cohort,
                person: person,
              ).pushForResult<void>(context),
            ),
          ),
          onEncourageAll: _mayEncourageAll(state)
              ? () => unawaited(_encourageAll(context))
              : null,
          onOpenLeaderboard:
              state is ServantCohortComingSoon ||
                  _cohortsWithBoardOff.contains(cohort.id)
              ? null
              : () => unawaited(_openLeaderboard(cohort)),
        ),
      ),
    );
  }

  bool _mayEncourageAll(ServantCohortState state) =>
      !widget.cohort.isServantsCohort &&
      state is ServantCohortLoaded &&
      state.summary.needsEncouragementCount > 0;

  void _reportOutcome(BuildContext context, ServantCohortState state) {
    final texts = Translations.of(context).notebookClass;
    final bootstrap = context.read<SpiritualNotebookBootstrapCubit>();
    if (state
        case ServantCohortLoadFailed(
              error: CoreForbiddenException(),
            ) ||
            ServantCohortEncourageFailed(error: CoreForbiddenException())) {
      unawaited(bootstrap.load(force: true));
    }
    if (state case ServantCohortLoaded(:final summary)) {
      widget.onSummaryLoaded(summary);
    }
    final message = switch (state) {
      ServantCohortEncouraged(:final result) => texts.encouragement.sentToAll(
        count: result.sent.length,
      ),
      ServantCohortEncourageFailed(error: CoreRateLimitedException()) =>
        texts.encouragement.dailyLimit,
      ServantCohortEncourageFailed(:final error) => error.userMessage,
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _encourageAll(BuildContext context) async {
    final texts = Translations.of(context).notebookClass;

    if (_isSheetOpen) return;
    _isSheetOpen = true;
    final String? text;
    try {
      text = await EncouragementSheet.show(
        context,
        title: texts.encouragement.forAllTitle,
      );
    } finally {
      _isSheetOpen = false;
    }
    if (text == null || !context.mounted) return;

    await _cubit.encourageAllNeeding(text: text);
  }

  Future<void> _openLeaderboard(CoreCohort cohort) => openPageUnlessOneIsOpen(
    () => ServantLeaderboardRoute(
      cohort: cohort,
    ).pushForResult<ServantLeaderboardOutcome>(context),
    onClosed: (outcome) async {
      if (outcome != ServantLeaderboardOutcome.featureDisabled) return;
      setState(() => _cohortsWithBoardOff.add(cohort.id));
    },
  );

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}
