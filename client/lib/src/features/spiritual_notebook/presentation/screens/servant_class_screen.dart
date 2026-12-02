import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantClassScreen extends StatefulWidget {
  final VoidCallback? onOpenRequests;
  final VoidCallback? onOpenLeaderboard;
  final VoidCallback? onOpenNotifications;

  const ServantClassScreen({
    this.onOpenRequests,
    this.onOpenLeaderboard,
    this.onOpenNotifications,
    super.key,
  });

  @override
  State<ServantClassScreen> createState() => _ServantClassScreenState();
}

class _ServantClassScreenState extends State<ServantClassScreen> {
  late final ServantClassCubit _cubit = ServantClassCubit(
    supervisionApi: globalProviderContainer.read(coreSupervisionApiProvider),
    personResolver: globalProviderContainer.read(
      personDirectoryResolverProvider,
    ),
  );

  String? _loadedCohortId;
  bool _isSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _maybeLoadCohort(
      context.read<SpiritualNotebookBootstrapCubit>().state.selectedCohort,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _cubit,
      child:
          BlocConsumer<
            SpiritualNotebookBootstrapCubit,
            SpiritualNotebookBootstrapState
          >(
            listener: (context, bootstrap) {
              _maybeLoadCohort(bootstrap.selectedCohort);
            },
            builder: (context, bootstrap) {
              final cohort = bootstrap.selectedCohort;

              if (bootstrap.isLoading && cohort == null) {
                return const Center(child: CircularProgressIndicator());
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

              return BlocBuilder<ServantClassCubit, ServantClassState>(
                builder: (context, state) => ServantClassContent(
                  cohort: cohort,
                  cohorts: bootstrap.cohorts,
                  pendingRequestsCount: bootstrap.pendingRequestsCount,
                  state: state,
                  onRefresh: () => _cubit.loadCohort(cohort.id),
                  onPickCohort: () => unawaited(
                    _pickCohort(context, bootstrap.cohorts, cohort),
                  ),
                  onFilterSelected: _cubit.setFilter,
                  onMemberTap: (person) =>
                      _openChild(context, cohort: cohort, person: person),
                  onOpenRequests: widget.onOpenRequests,
                  onOpenLeaderboard: widget.onOpenLeaderboard,
                  onOpenNotifications: widget.onOpenNotifications,
                ),
              );
            },
          ),
    );
  }

  void _maybeLoadCohort(CoreCohort? cohort) {
    if (cohort == null || _loadedCohortId == cohort.id) return;
    _loadedCohortId = cohort.id;
    unawaited(_cubit.loadCohort(cohort.id));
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

  void _openChild(
    BuildContext context, {
    required CoreCohort cohort,
    required ResolvedPersonInfo person,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServantChildScreen(cohort: cohort, person: person),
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
  static const Key cohortSwitcher = ValueKey(
    (ServantClassScreenKeys, #cohortSwitcher),
  );
  static const Key notificationsButton = ValueKey(
    (ServantClassScreenKeys, #notificationsButton),
  );
  static const Key statMarkedToday = ValueKey(
    (ServantClassScreenKeys, #statMarkedToday),
  );
  static const Key statNeedsFollowUp = ValueKey(
    (ServantClassScreenKeys, #statNeedsFollowUp),
  );
  static const Key statPendingRequests = ValueKey(
    (ServantClassScreenKeys, #statPendingRequests),
  );
  static const Key leaderboardCard = ValueKey(
    (ServantClassScreenKeys, #leaderboardCard),
  );
  static const Key memberList = ValueKey((ServantClassScreenKeys, #memberList));
  static const Key emptyState = ValueKey((ServantClassScreenKeys, #emptyState));

  static Key filterChipFor(ServantClassFilter filter) =>
      ValueKey((ServantClassScreenKeys, #filterChipFor, filter));
}
