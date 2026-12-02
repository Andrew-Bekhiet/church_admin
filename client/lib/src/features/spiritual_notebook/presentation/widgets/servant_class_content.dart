import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantClassContent extends StatelessWidget {
  final CoreCohort cohort;
  final List<CoreCohort> cohorts;
  final int pendingRequestsCount;
  final ServantClassState state;
  final Future<void> Function() onRefresh;
  final VoidCallback onPickCohort;
  final ValueChanged<ServantClassFilter> onFilterSelected;
  final ValueChanged<ResolvedPersonInfo> onMemberTap;
  final VoidCallback? onOpenRequests;
  final VoidCallback? onOpenLeaderboard;
  final VoidCallback? onOpenNotifications;

  const ServantClassContent({
    required this.cohort,
    required this.cohorts,
    required this.pendingRequestsCount,
    required this.state,
    required this.onRefresh,
    required this.onPickCohort,
    required this.onFilterSelected,
    required this.onMemberTap,
    this.onOpenRequests,
    this.onOpenLeaderboard,
    this.onOpenNotifications,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = ServantNotebookColors.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;
    final summary = state.summary;
    final members = state.filteredMembers;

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
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      cohort.isServantsCohort ? 'متابعة الخدام' : 'فصلي',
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
              if (cohorts.length > 1)
                FilledButton.tonalIcon(
                  key: ServantClassScreenKeys.cohortSwitcher,
                  onPressed: onPickCohort,
                  icon: const Icon(Symbols.swap_horiz, size: 18),
                  label: const Text('تغيير'),
                ),
              if (onOpenNotifications != null)
                IconButton.filledTonal(
                  key: ServantClassScreenKeys.notificationsButton,
                  tooltip: 'الإشعارات',
                  onPressed: onOpenNotifications,
                  icon: const Icon(Symbols.notifications),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: ServantStatCard(
                  key: ServantClassScreenKeys.statMarkedToday,
                  value:
                      '${summary?.markedTodayCount ?? 0} من ${summary?.linkedCount ?? 0}',
                  label: 'علّموا النهارده',
                ),
              ),
              Expanded(
                child: ServantStatCard(
                  key: ServantClassScreenKeys.statNeedsFollowUp,
                  value: '${summary?.needsEncouragementCount ?? 0}',
                  label: 'محتاجين متابعة',
                  semanticHint: 'اضغط لعرض المحتاجين متابعة',
                  onTap: () =>
                      onFilterSelected(ServantClassFilter.needsFollowUp),
                ),
              ),
              if (!cohort.isServantsCohort)
                Expanded(
                  child: ServantStatCard(
                    key: ServantClassScreenKeys.statPendingRequests,
                    value: '$pendingRequestsCount',
                    label: 'طلبات مستنياك',
                    semanticHint: 'اضغط لفتح الطلبات',
                    onTap: onOpenRequests,
                  ),
                ),
            ],
          ),
          if (!cohort.isServantsCohort) ...[
            const SizedBox(height: 12),
            Card.outlined(
              key: ServantClassScreenKeys.leaderboardCard,
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: notebookColors.warningContainer,
                  foregroundColor: notebookColors.onWarningContainer,
                  child: const Icon(Symbols.trophy),
                ),
                title: const Text('ترتيب الفصل'),
                subtitle: const Text('شوف نقط وترتيب السنة الدراسية'),
                trailing: const Icon(Symbols.chevron_left),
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
                for (final filter in ServantClassFilter.values)
                  FilterChip(
                    key: ServantClassScreenKeys.filterChipFor(filter),
                    selected: state.filter == filter,
                    label: Text(filter.label),
                    onSelected: (_) => onFilterSelected(filter),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: state.isLoading && summary == null
                ? const Padding(
                    key: ValueKey('loading'),
                    padding: EdgeInsetsDirectional.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  )
                : state.errorMessage != null && summary == null
                ? CoreStatusView(
                    key: const ValueKey('error'),
                    icon: Symbols.error_outline,
                    title: 'حصلت مشكلة في تحميل البيانات',
                    subtitle: state.errorMessage ?? '',
                    actionLabel: 'إعادة المحاولة',
                    onAction: onRefresh,
                  )
                : members.isEmpty
                ? CoreStatusView(
                    key: ValueKey('empty_${state.filter.name}'),
                    icon: Symbols.person_search,
                    title: 'مفيش حد في القائمة دي',
                    subtitle: 'جرّب تغيّر الفلتر أو تعمل تحديث.',
                  )
                : Card.outlined(
                    key: ValueKey(
                      'members_${state.filter.name}_${members.length}',
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      key: ServantClassScreenKeys.memberList,
                      children: [
                        for (int i = 0; i < members.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          ServantMemberTile(
                            member: members[i],
                            person: _resolvePerson(state.directory, members[i]),
                            onTap: () => onMemberTap(
                              _resolvePerson(state.directory, members[i]),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  ResolvedPersonInfo _resolvePerson(
    Map<String, ResolvedPersonInfo> directory,
    CohortMemberSummary member,
  ) =>
      directory[member.personRef] ??
      ResolvedPersonInfo(
        personRef: member.personRef,
        displayName: member.isCoreOnlyPerson
            ? ResolvedPersonInfo.coreOnlyFallbackName
            : member.personRef,
        isCoreOnly: member.isCoreOnlyPerson,
      );
}
