import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantClassScreen extends StatefulWidget {
  final VoidCallback? onOpenRequests;
  final VoidCallback? onOpenLeaderboard;

  const ServantClassScreen({
    this.onOpenRequests,
    this.onOpenLeaderboard,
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

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);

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
              _maybeLoadCohort(cohort);

              if (bootstrap.isLoading && cohort == null) {
                return const Center(child: CircularProgressIndicator());
              }

              if (cohort == null) {
                return CoreStatusView(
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
                builder: (context, state) {
                  final summary = state.summary;
                  final members = state.filteredMembers;

                  return RefreshIndicator(
                    onRefresh: () => _cubit.loadCohort(cohort.id),
                    child: ListView(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        16,
                        12,
                        16,
                        24,
                      ),
                      children: [
                        Row(
                          spacing: 12,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 2,
                                children: [
                                  Text(
                                    cohort.isServantsCohort
                                        ? 'متابعة الخدام'
                                        : 'فصلي',
                                    style: textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${cohort.name} · ${summary?.items.length ?? 0} ${cohort.isServantsCohort ? 'خادم' : 'مخدوم'}',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (bootstrap.cohorts.length > 1)
                              FilledButton.tonalIcon(
                                onPressed: () => _pickCohort(
                                  context,
                                  bootstrap.cohorts,
                                  cohort,
                                ),
                                icon: const Icon(Symbols.swap_horiz, size: 18),
                                label: const Text('تغيير'),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          spacing: 8,
                          children: [
                            Expanded(
                              child: ServantStatCard(
                                value:
                                    '${summary?.markedTodayCount ?? 0} من ${summary?.linkedCount ?? 0}',
                                label: 'علّموا النهارده',
                              ),
                            ),
                            Expanded(
                              child: ServantStatCard(
                                value:
                                    '${summary?.needsEncouragementCount ?? 0}',
                                label: 'محتاجين متابعة',
                                onTap: () => _cubit.setFilter(
                                  ServantClassFilter.needsFollowUp,
                                ),
                              ),
                            ),
                            if (!cohort.isServantsCohort)
                              Expanded(
                                child: ServantStatCard(
                                  value: '${bootstrap.pendingRequestsCount}',
                                  label: 'طلبات مستنياك',
                                  onTap: widget.onOpenRequests,
                                ),
                              ),
                          ],
                        ),
                        if (!cohort.isServantsCohort) ...[
                          const SizedBox(height: 12),
                          Card.outlined(
                            clipBehavior: Clip.antiAlias,
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: ServantThemeColors.warning
                                    .withValues(alpha: 0.16),
                                foregroundColor: ServantThemeColors.warning,
                                child: const Icon(Symbols.trophy),
                              ),
                              title: const Text('ترتيب الفصل'),
                              subtitle: const Text(
                                'شوف نقط وترتيب السنة الدراسية',
                              ),
                              trailing: const Icon(Symbols.chevron_left),
                              onTap: widget.onOpenLeaderboard,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            spacing: 8,
                            children: [
                              for (final filter in ServantClassFilter.values)
                                FilterChip(
                                  selected: state.filter == filter,
                                  label: Text(filter.label),
                                  onSelected: (_) => _cubit.setFilter(filter),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (state.isLoading && summary == null)
                          const Padding(
                            padding: EdgeInsetsDirectional.all(32),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (state.errorMessage case final error?
                            when summary == null)
                          CoreStatusView(
                            icon: Symbols.error_outline,
                            title: 'حصلت مشكلة في تحميل البيانات',
                            subtitle: error,
                            actionLabel: 'إعادة المحاولة',
                            onAction: () =>
                                unawaited(_cubit.loadCohort(cohort.id)),
                          )
                        else if (members.isEmpty)
                          const CoreStatusView(
                            icon: Symbols.person_search,
                            title: 'مفيش حد في القائمة دي',
                            subtitle: 'جرّب تغيّر الفلتر أو تعمل تحديث.',
                          )
                        else
                          Card.outlined(
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: [
                                for (int i = 0; i < members.length; i++) ...[
                                  if (i > 0) const Divider(height: 1),
                                  ServantMemberTile(
                                    member: members[i],
                                    person:
                                        state.directory[members[i].personRef] ??
                                        ResolvedPersonInfo(
                                          personRef: members[i].personRef,
                                          displayName:
                                              members[i].isCoreOnlyPerson
                                              ? ResolvedPersonInfo
                                                    .coreOnlyFallbackName
                                              : members[i].personRef,
                                          isCoreOnly:
                                              members[i].isCoreOnlyPerson,
                                        ),
                                    onTap: () => _openChild(
                                      context,
                                      cohort: cohort,
                                      member: members[i],
                                      person:
                                          state.directory[members[i]
                                              .personRef] ??
                                          ResolvedPersonInfo(
                                            personRef: members[i].personRef,
                                            displayName:
                                                members[i].isCoreOnlyPerson
                                                ? ResolvedPersonInfo
                                                      .coreOnlyFallbackName
                                                : members[i].personRef,
                                            isCoreOnly:
                                                members[i].isCoreOnlyPerson,
                                          ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                },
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
  }

  void _openChild(
    BuildContext context, {
    required CoreCohort cohort,
    required CohortMemberSummary member,
    required ResolvedPersonInfo person,
  }) {
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ServantChildScreen(
            cohort: cohort,
            person: person,
          ),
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
