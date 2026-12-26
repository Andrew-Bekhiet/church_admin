import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «فصلي»: the selected cohort in three tabs: «المخدومين» (Church Admin's
/// list), «المتابعة» (the Core's follow-up; while it is off the tab is
/// tagged «قريبا», does not open, and the screen opens on «المخدومين») and
/// «الطلبات» (the link and edit requests of all his classes, with the
/// bell's count).
class ServantClassScreen extends StatefulWidget {
  const ServantClassScreen({super.key});

  @override
  State<ServantClassScreen> createState() => _ServantClassScreenState();
}

class _ServantClassScreenState extends State<ServantClassScreen>
    with SingleTickerProviderStateMixin {
  static const int _peopleTabIndex = 0;
  static const int _followUpTabIndex = 1;
  static const int _tabCount = 3;

  final bool _isFollowUpOn =
      FeatureFlagsRepository.I.enableSpiritualNotebookSupervision;
  final bool _areGroupRulesOn =
      FeatureFlagsRepository.I.enableSpiritualNotebookGroupRules;
  late final TabController _tabs = TabController(
    length: _tabCount,
    vsync: this,
    initialIndex: _isFollowUpOn ? _followUpTabIndex : _peopleTabIndex,
  );
  bool _isSheetOpen = false;

  /// The last summary «المتابعة» loaded, for the header's member count.
  CohortSummary? _followedSummary;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('فصلي')),
      body: CoreSessionGate(
        child:
            BlocBuilder<
              SpiritualNotebookBootstrapCubit,
              SpiritualNotebookBootstrapState
            >(
              builder: (context, bootstrap) {
                final cohort = bootstrap.selectedCohort;
                if (cohort == null && bootstrap.isLoading) {
                  return const NotebookSkeleton.page(
                    key: ServantClassScreenKeys.loading,
                    shape: NotebookSkeletonShape.rows,
                  );
                }
                if (bootstrap case SpiritualNotebookBootstrapFailed(
                  :final error,
                )) {
                  return CoreStatusView.retryableError(
                    key: ServantClassScreenKeys.loadFailed,
                    title: 'تعذر تحميل الفصول',
                    message: error.userMessage,
                    onRetry: () => unawaited(
                      context.read<SpiritualNotebookBootstrapCubit>().load(
                        force: true,
                      ),
                    ),
                  );
                }
                if (cohort == null) {
                  return CoreStatusView(
                    key: ServantClassScreenKeys.emptyState,
                    icon: Symbols.groups,
                    title: 'مفيش فصول متاحة دلوقتي',
                    subtitle: 'لو عندك خدمة أو فصل في Church Admin هتظهر هنا بعد المزامنة.',
                    actionLabel: 'تحديث',
                    onAction: () => unawaited(
                      context.read<SpiritualNotebookBootstrapCubit>().load(
                        force: true,
                      ),
                    ),
                  );
                }
                final requestsCount = bootstrap.pendingRequestsCount;

                return Column(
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
                        onPickCohort: bootstrap.cohorts.length > 1
                            ? () => unawaited(
                                _pickCohort(
                                  context,
                                  bootstrap.cohorts,
                                  cohort,
                                ),
                              )
                            : null,
                        onOpenRules: _areGroupRulesOn
                            ? () => unawaited(
                                CohortRulesRoute(cohort: cohort).push(context),
                              )
                            : null,
                      ),
                    ),
                    TabBar(
                      controller: _tabs,
                      onTap: _isFollowUpOn ? null : _keepFollowUpClosed,
                      tabs: [
                        const Tab(
                          key: ServantClassScreenKeys.peopleTab,
                          text: 'المخدومين',
                        ),
                        if (_isFollowUpOn)
                          const Tab(
                            key: ServantClassScreenKeys.followUpTab,
                            text: 'المتابعة',
                          )
                        else
                          const Tab(
                            key: ServantClassScreenKeys.followUpTab,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                spacing: 6,
                                children: [
                                  Text('المتابعة'),
                                  SpiritualNotebookTag.comingSoon(),
                                ],
                              ),
                            ),
                          ),
                        Tab(
                          key: ServantClassScreenKeys.requestsTab,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              switch (requestsCount) {
                                0 => 'الطلبات',
                                final count =>
                                  'الطلبات (${count.inArabicDigits})',
                              },
                              key: ServantClassScreenKeys.requestsLabel,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabs,
                        physics: _isFollowUpOn
                            ? null
                            : const NeverScrollableScrollPhysics(),
                        children: [
                          ServantCohortPeopleView(
                            key: ValueKey(cohort.id),
                            cohort: cohort,
                          ),
                          ServantCohortFollowUpView(
                            cohort: cohort,
                            onSummaryLoaded: (summary) =>
                                setState(() => _followedSummary = summary),
                          ),
                          const ServantRequestsScreen(),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
      ),
    );
  }

  /// While follow-up is off its tab shows but does not open: a tap on it
  /// goes back to the tab it left.
  void _keepFollowUpClosed(int index) {
    if (index == _followUpTabIndex) _tabs.index = _tabs.previousIndex;
  }

  Future<void> _pickCohort(
    BuildContext context,
    List<CoreCohort> cohorts,
    CoreCohort selected,
  ) async {
    if (_isSheetOpen) return;
    _isSheetOpen = true;
    try {
      final picked = await showModalBottomSheet<CoreCohort>(
        context: context,
        showDragHandle: true,
        builder: (context) => ListView(
          shrinkWrap: true,
          children: [
            for (final cohort in cohorts)
              ListTile(
                key: ServantClassScreenKeys.cohortOptionFor(cohort.id),
                leading: Icon(
                  cohort.isServantsCohort
                      ? Symbols.shield_person
                      : Symbols.groups,
                ),
                title: Text(cohort.name),
                subtitle: Text(cohort.kind.label),
                trailing: cohort.id == selected.id
                    ? const Icon(Symbols.check)
                    : null,
                onTap: () => Navigator.of(context).pop(cohort),
              ),
          ],
        ),
      );

      if (picked != null && context.mounted) {
        context.read<SpiritualNotebookBootstrapCubit>().selectCohort(picked);
      }
    } finally {
      _isSheetOpen = false;
    }
  }

  @override
  void dispose() {
    _tabs.dispose();

    super.dispose();
  }
}

abstract final class ServantClassScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((ServantClassScreenKeys, #loading));
  static const Key emptyState = ValueKey((ServantClassScreenKeys, #emptyState));
  static const Key loadFailed = ValueKey((ServantClassScreenKeys, #loadFailed));
  static const Key peopleTab = ValueKey((ServantClassScreenKeys, #peopleTab));
  static const Key followUpTab = ValueKey(
    (ServantClassScreenKeys, #followUpTab),
  );
  static const Key requestsTab = ValueKey(
    (ServantClassScreenKeys, #requestsTab),
  );
  static const Key requestsLabel = ValueKey(
    (ServantClassScreenKeys, #requestsLabel),
  );

  static Key cohortOptionFor(String cohortId) =>
      ValueKey((ServantClassScreenKeys, #cohortOptionFor, cohortId));
}
