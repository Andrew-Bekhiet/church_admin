import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The «فصلي» tab: the selected cohort's members. It reads them only while
/// the tab is the one shown, as each read is logged for every member
/// (church-admin.md §A14).
class ServantClassScreen extends StatefulWidget {
  final VoidCallback? onOpenRequests;
  final VoidCallback? onOpenNotifications;

  const ServantClassScreen({
    this.onOpenRequests,
    this.onOpenNotifications,
    super.key,
  });

  @override
  State<ServantClassScreen> createState() => _ServantClassScreenState();
}

class _ServantClassScreenState extends State<ServantClassScreen> {
  late final ServantCohortCubit _cubit = ServantCohortCubit(
    supervisionApi: globalProviderContainer.read(coreSupervisionApiProvider),
    personResolver: globalProviderContainer.read(
      personDirectoryResolverProvider,
    ),
  );

  String? _loadedCohortId;

  /// Cohorts whose points board answered 403 `feature_disabled`: their
  /// board card is hidden (church-admin.md §A15).
  final Set<String> _cohortsWithBoardOff = {};
  bool _isSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _loadCohortIfShown();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child: MultiBlocListener(
        listeners: [
          BlocListener<HomeCubit, HomeState>(
            listenWhen: (previous, current) =>
                previous.currentTab != current.currentTab,
            listener: (context, _) => _loadCohortIfShown(),
          ),
          BlocListener<
            SpiritualNotebookBootstrapCubit,
            SpiritualNotebookBootstrapState
          >(
            listenWhen: (previous, current) =>
                previous.selectedCohort != current.selectedCohort,
            listener: (context, _) => _loadCohortIfShown(),
          ),
          BlocListener<ServantCohortCubit, ServantCohortState>(
            listener: _reportOutcome,
          ),
        ],
        child:
            BlocBuilder<
              SpiritualNotebookBootstrapCubit,
              SpiritualNotebookBootstrapState
            >(
              builder: (context, bootstrap) {
                final cohort = bootstrap.selectedCohort;
                if (cohort == null && bootstrap.isLoading) {
                  return const Center(
                    key: ServantClassScreenKeys.loading,
                    child: CircularProgressIndicator(),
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

                return BlocBuilder<ServantCohortCubit, ServantCohortState>(
                  builder: (context, state) => ServantCohortContent(
                    cohort: cohort,
                    canSwitchCohort: bootstrap.cohorts.length > 1,
                    pendingRequestsCount: bootstrap.pendingRequestsCount,
                    state: state,
                    onRefresh: () => _cubit.loadCohort(cohort),
                    onPickCohort: () => unawaited(
                      _pickCohort(context, bootstrap.cohorts, cohort),
                    ),
                    onFilterSelected: _cubit.setFilter,
                    onMemberTap: (person) =>
                        _openMember(context, cohort: cohort, person: person),
                    onEncourageAll: _mayEncourageAll(cohort, state)
                        ? () => unawaited(_encourageAll(context))
                        : null,
                    onOpenRequests: widget.onOpenRequests,
                    onOpenLeaderboard: _cohortsWithBoardOff.contains(cohort.id)
                        ? null
                        : () => _openLeaderboard(context, cohort),
                    onOpenNotifications: widget.onOpenNotifications,
                  ),
                );
              },
            ),
      ),
    );
  }

  /// Loads the selected cohort once this tab is the one shown, and again
  /// when another cohort is picked.
  void _loadCohortIfShown() {
    final cohort = context
        .read<SpiritualNotebookBootstrapCubit>()
        .state
        .selectedCohort;
    final isShown =
        context.read<HomeCubit>().state.currentTab == HomeTab.servantClass;
    if (cohort == null || !isShown || _loadedCohortId == cohort.id) return;
    _loadedCohortId = cohort.id;
    unawaited(_cubit.loadCohort(cohort));
  }

  /// «شجّع الكل» is for a class or a service with someone who needs it
  /// (church-admin.md §A8, §A13).
  bool _mayEncourageAll(CoreCohort cohort, ServantCohortState state) =>
      !cohort.isServantsCohort &&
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
    if (state case ServantCohortLoaded(:final pendingLinkRequests?)) {
      bootstrap.setPendingRequestsCount(pendingLinkRequests);
    } else if (state is ServantCohortLoaded &&
        (bootstrap.state.selectedCohort?.isServantsCohort ?? false)) {
      bootstrap.setPendingRequestsCount(0);
    }
    final message = switch (state) {
      ServantCohortEncouraged(:final result) =>
        'اتبعت تشجيع لـ ${result.sent.length}',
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
        recipient: 'كل اللي محتاجين تشجيع',
      );
    } finally {
      _isSheetOpen = false;
    }
    if (text == null || !context.mounted) return;

    await _cubit.encourageAllNeeding(text: text);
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
                subtitle: Text(
                  cohort.isServantsCohort ? 'متابعة الخدام' : 'فصل / خدمة',
                ),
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

  void _openMember(
    BuildContext context, {
    required CoreCohort cohort,
    required ResolvedPersonInfo person,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServantMemberScreen(cohort: cohort, person: person),
      ),
    );
  }

  void _openLeaderboard(BuildContext context, CoreCohort cohort) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServantLeaderboardScreen(
          cohort: cohort,
          onFeatureDisabled: () =>
              setState(() => _cohortsWithBoardOff.add(cohort.id)),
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

abstract final class ServantClassScreenKeys extends WidgetKeys {
  static const Key loading = ValueKey((ServantClassScreenKeys, #loading));
  static const Key emptyState = ValueKey((ServantClassScreenKeys, #emptyState));

  static Key cohortOptionFor(String cohortId) =>
      ValueKey((ServantClassScreenKeys, #cohortOptionFor, cohortId));
}
