import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One cohort of the class page: its header over its tabs. It owns the list of
/// the cohort's requests, which their tab shows and counts. While follow-up is
/// off that list is read only once the tab is opened.
class ServantClassCohortView extends StatefulWidget {
  final CoreCohort cohort;

  /// The cohorts he may switch between.
  final List<CoreCohort> cohorts;

  const ServantClassCohortView({
    required this.cohort,
    required this.cohorts,
    super.key,
  });

  @override
  State<ServantClassCohortView> createState() => _ServantClassCohortViewState();
}

class _ServantClassCohortViewState extends State<ServantClassCohortView> {
  final bool _isFollowUpOn =
      FeatureFlagsRepository.I.enableSpiritualNotebookSupervision;
  final bool _areGroupRulesOn =
      FeatureFlagsRepository.I.enableSpiritualNotebookGroupRules;
  late final SpiritualNotebookBootstrapCubit _bootstrap = context
      .read<SpiritualNotebookBootstrapCubit>();
  late final ServantRequestsCubit _requests = ServantRequestsCubit(
    onDecided: (decided) => switch (decided) {
      final decided? => _bootstrap.lowerPendingRequestsCount(decided),
      null => unawaited(_bootstrap.recountPendingRequests()),
    },
  );
  bool _isFollowingRequests = false;

  /// The cohort whose requests tab was last left.
  String? _requestsLeftFor;

  /// The last summary «المتابعة» loaded, for the header's member count.
  CohortSummary? _followedSummary;

  @override
  void initState() {
    super.initState();
    if (_isFollowUpOn) _followRequests();
  }

  @override
  Widget build(BuildContext context) {
    final cohort = widget.cohort;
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
                builder: (context, requests) => ServantClassTabs(
                  views: cohort.isServantsCohort
                      ? {ServantClassTab.followUp: followUp}
                      : {
                          ServantClassTab.followUp: followUp,
                          ServantClassTab.requests: ServantRequestsView(
                            key: ValueKey((ServantRequestsView, cohort.id)),
                            cohort: cohort,
                          ),
                          ServantClassTab.people: ServantCohortPeopleView(
                            key: ValueKey(cohort.id),
                            cohort: cohort,
                          ),
                        },
                  initial: cohort.isServantsCohort || _isFollowUpOn
                      ? ServantClassTab.followUp
                      : ServantClassTab.people,
                  isFollowUpOn: _isFollowUpOn,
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

  /// The list is read once for a cohort; opening its tab again after leaving it
  /// reads it again.
  void _onTabOpened(ServantClassTab tab, {required ServantClassTab from}) {
    if (from == ServantClassTab.requests) _requestsLeftFor = widget.cohort.id;
    if (tab != ServantClassTab.requests) return;
    _followRequests();
    final state = _requests.state;
    if (_requestsLeftFor == widget.cohort.id &&
        state is ServantRequestsLoaded &&
        state is! ServantRequestsSubmitting) {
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
              subtitle: Text(cohort.kind.label),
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
