import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/current_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_class_tab.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_questions_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_cohort_follow_up_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_cohort_people_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_outcome_listener.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_class_tabs.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/request_cohorts_while_shown.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/rule_questions_access.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One cohort of the class page: its header over its tabs. It owns the list of
/// the cohort's requests, which their tab shows and counts. While follow-up is
/// off that list is read only once the tab is opened.
class ServantClassCohortView extends ConsumerStatefulWidget {
  final CoreCohort cohort;

  /// The cohorts he may switch between.
  final List<CoreCohort> cohorts;

  const ServantClassCohortView({
    required this.cohort,
    required this.cohorts,
    super.key,
  });

  @override
  ConsumerState<ServantClassCohortView> createState() =>
      _ServantClassCohortViewState();
}

class _ServantClassCohortViewState
    extends ConsumerState<ServantClassCohortView> {
  late final bool _isFollowUpOn = ref
      .read(featureFlagsRepoProvider)
      .enableSpiritualNotebookSupervision;
  late final bool _areGroupRulesOn = ref
      .read(featureFlagsRepoProvider)
      .enableSpiritualNotebookGroupRules;
  late final SpiritualNotebookBootstrapCubit _bootstrap = context
      .read<SpiritualNotebookBootstrapCubit>();
  late final ServantRequestsCubit _requests = ServantRequestsCubit(
    onDecided: _bootstrap.lowerOrRecountPendingRequests,
    onDecidedCountUnknown: () => unawaited(_bootstrap.recountPendingRequests()),
    supervisionApi: ref.read(coreSupervisionApiProvider),
    personResolver: ref.read(personDirectoryResolverProvider),
  );
  bool _isFollowingRequests = false;

  String? _lastLeftRequestsCohortId;

  // The last summary «المتابعة» loaded, for the header's member count.
  CohortSummary? _followedSummary;

  @override
  void initState() {
    super.initState();
    if (_isFollowUpOn) _followRequests();
  }

  @override
  Widget build(BuildContext context) {
    final cohort = widget.cohort;
    final featureFlags = ref.read(featureFlagsRepoProvider);
    final showsAnswers =
        _isFollowUpOn &&
        context.select<SpiritualNotebookBootstrapCubit, bool>(
          (bootstrap) => bootstrap.state.hasRuleQuestionsWith(featureFlags),
        );
    final followUp = ServantCohortFollowUpView(
      cohort: cohort,
      onSummaryLoaded: (summary) => setState(() => _followedSummary = summary),
    );

    return BlocProvider.value(
      value: _requests,
      child: ServantRequestsOutcomeListener(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: 16,
                top: 8,
                end: 16,
              ),
              child: ServantCohortHeader(
                cohort: cohort,
                memberCount: switch (_followedSummary) {
                  final summary? when summary.cohortId == cohort.id =>
                    summary.items.length,
                  _ => null,
                },
                onPickCohort: widget.cohorts.length > 1
                    ? () => unawaited(_pickCohort())
                    : null,
                onOpenRules: _areGroupRulesOn
                    ? () => unawaited(
                        CohortRulesRoute(cohort: cohort).push(context),
                      )
                    : null,
              ),
            ),
            Expanded(
              child: BlocBuilder<ServantRequestsCubit, ServantRequestsState>(
                builder: (_, requests) => ServantClassTabs(
                  views: {
                    ServantClassTab.followUp: followUp,
                    if (showsAnswers)
                      ServantClassTab.answers: CohortQuestionsView(
                        cohort: cohort,
                      ),
                    if (!cohort.isServantsCohort) ...{
                      ServantClassTab.requests: ServantRequestsView(
                        key: ValueKey((ServantRequestsView, cohort.id)),
                        cohort: cohort,
                      ),
                      ServantClassTab.people: ServantCohortPeopleView(
                        key: ValueKey(cohort.id),
                        cohort: cohort,
                      ),
                    },
                  },
                  initial: cohort.isServantsCohort || _isFollowUpOn
                      ? ServantClassTab.followUp
                      : ServantClassTab.people,
                  closedTabs: {
                    if (!_isFollowUpOn) ServantClassTab.followUp,
                  },
                  requestsCount: switch (requests) {
                    final ServantRequestsLoaded loaded => loaded.totalCount,
                    _ => 0,
                  },
                  onOpened: _onTabOpened,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The list is read once for a cohort; opening its tab again after leaving it
  // reads it again.
  void _onTabOpened(ServantClassTab tab, {required ServantClassTab from}) {
    if (from == ServantClassTab.requests) {
      _lastLeftRequestsCohortId = widget.cohort.id;
    }
    if (tab != ServantClassTab.requests) return;
    _followRequests();
    if (_lastLeftRequestsCohortId == widget.cohort.id &&
        _requests.state is ServantRequestsLoaded) {
      unawaited(_requests.refresh());
    }
  }

  void _followRequests() {
    if (_isFollowingRequests) return;
    _isFollowingRequests = true;
    _requests.followCohorts(_bootstrap.selectedRequestCohortWhileShown);
  }

  Future<void> _pickCohort() async {
    if (!context.isCurrentRoute) return;
    final picked = await showModalBottomSheet<CoreCohort>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          for (final cohort in widget.cohorts)
            ListTile(
              key: ServantClassCohortViewKeys.cohortOptionFor(cohort.id),
              leading: Icon(
                cohort.isServantsCohort
                    ? Symbols.shield_person
                    : Symbols.groups,
              ),
              title: Text(cohort.name),
              subtitle: Text(
                Translations.of(context).notebookClass
                    .cohortKind(kind: cohort.kind),
              ),
              trailing: cohort.id == widget.cohort.id
                  ? const Icon(Symbols.check)
                  : null,
              onTap: () => context.popIfCurrent(cohort),
            ),
        ],
      ),
    );
    if (picked != null && mounted) _bootstrap.selectCohort(picked);
  }

  @override
  void dispose() {
    unawaited(_requests.close());

    super.dispose();
  }
}

abstract final class ServantClassCohortViewKeys extends WidgetKeys {
  static Key cohortOptionFor(String cohortId) =>
      ValueKey((ServantClassCohortViewKeys, #cohortOptionFor, cohortId));
}
