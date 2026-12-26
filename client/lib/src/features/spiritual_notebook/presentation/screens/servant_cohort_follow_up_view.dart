import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// «المتابعة»: the selected cohort's members as the Core follows them. It reads
/// them only while it is shown, as each read is logged for every member, and
/// reads nothing while follow-up is off.
class ServantCohortFollowUpView extends StatefulWidget {
  final CoreCohort cohort;

  /// Told each summary it loads, for the header's member count.
  final ValueChanged<CohortSummary> onSummaryLoaded;

  const ServantCohortFollowUpView({
    required this.cohort,
    required this.onSummaryLoaded,
    super.key,
  });

  @override
  State<ServantCohortFollowUpView> createState() =>
      _ServantCohortFollowUpViewState();
}

class _ServantCohortFollowUpViewState extends State<ServantCohortFollowUpView> {
  late final ServantCohortCubit _cubit = ServantCohortCubit();

  /// Cohorts whose points board answered 403 `feature_disabled`: their board
  /// card is hidden.
  final Set<String> _cohortsWithBoardOff = {};
  bool _isSheetOpen = false;
  bool _isBoardOpen = false;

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
            ServantMemberRoute(cohort: cohort, person: person).push(context),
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

  /// «شجّع المحتاجين» is for a class or a service with someone who needs it.
  bool _mayEncourageAll(ServantCohortState state) =>
      !widget.cohort.isServantsCohort &&
      state is ServantCohortLoaded &&
      state.summary.needsEncouragementCount > 0;

  void _reportOutcome(BuildContext context, ServantCohortState state) {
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
      ServantCohortEncouraged(:final result) =>
        'اتبعت تشجيع لـ ${result.sent.length.inArabicDigits}',
      ServantCohortEncourageFailed(error: CoreRateLimitedException()) =>
        'وصلت للحد اليومي للتشجيع (٥ مرات يومياً)',
      ServantCohortEncourageFailed(:final error) => error.userMessage,
      _ => null,
    };
    if (message == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _encourageAll(BuildContext context) async {
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    final String? text;
    try {
      text = await EncouragementSheet.show(
        context,
        title: 'تشجيع لكل اللي محتاجين تشجيع',
      );
    } finally {
      _isSheetOpen = false;
    }
    if (text == null || !context.mounted) return;

    await _cubit.encourageAllNeeding(text: text);
  }

  Future<void> _openLeaderboard(CoreCohort cohort) async {
    if (_isBoardOpen) return;
    _isBoardOpen = true;
    final ServantLeaderboardOutcome? outcome;
    try {
      outcome = await ServantLeaderboardRoute(
        cohort: cohort,
      ).pushForResult<ServantLeaderboardOutcome>(context);
    } finally {
      _isBoardOpen = false;
    }
    if (!mounted || outcome != ServantLeaderboardOutcome.featureDisabled) {
      return;
    }
    setState(() => _cohortsWithBoardOff.add(cohort.id));
  }

  @override
  void dispose() {
    unawaited(_cubit.close());

    super.dispose();
  }
}
