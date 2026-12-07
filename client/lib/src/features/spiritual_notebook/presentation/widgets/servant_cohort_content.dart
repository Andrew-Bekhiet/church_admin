import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// «فصلي»: the members of the selected cohort and what needs the servant.
class ServantCohortContent extends StatelessWidget {
  final CoreCohort cohort;
  final bool canSwitchCohort;
  final int pendingRequestsCount;
  final ServantCohortState state;
  final Future<void> Function() onRefresh;
  final VoidCallback onPickCohort;
  final ValueChanged<ServantCohortFilter> onFilterSelected;
  final ValueChanged<ResolvedPersonInfo> onMemberTap;

  /// Null hides «شجّع الكل».
  final VoidCallback? onEncourageAll;
  final VoidCallback? onOpenRequests;
  final VoidCallback? onOpenLeaderboard;
  final VoidCallback? onOpenNotifications;

  const ServantCohortContent({
    required this.cohort,
    required this.canSwitchCohort,
    required this.pendingRequestsCount,
    required this.state,
    required this.onRefresh,
    required this.onPickCohort,
    required this.onFilterSelected,
    required this.onMemberTap,
    this.onEncourageAll,
    this.onOpenRequests,
    this.onOpenLeaderboard,
    this.onOpenNotifications,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final notebookColors = SpiritualNotebookColors.of(context);
    final switchDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : Durations.medium2;
    final loaded = switch (state) {
      final ServantCohortLoaded loaded => loaded,
      _ => null,
    };
    final summary = loaded?.summary;
    final filter = loaded?.filter ?? ServantCohortFilter.all;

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
              if (canSwitchCohort)
                FilledButton.tonalIcon(
                  key: ServantCohortContentKeys.cohortSwitcher,
                  onPressed: onPickCohort,
                  icon: const Icon(Symbols.swap_horiz, size: 18),
                  label: const Text('تغيير'),
                ),
              if (onOpenNotifications case final openNotifications?)
                IconButton.filledTonal(
                  key: ServantCohortContentKeys.notificationsButton,
                  tooltip: 'الإشعارات',
                  onPressed: openNotifications,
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
                  key: ServantCohortContentKeys.statMarkedToday,
                  value:
                      '${summary?.markedTodayCount ?? 0} من ${summary?.linkedCount ?? 0}',
                  label: 'علّموا النهارده',
                ),
              ),
              Expanded(
                child: ServantStatCard(
                  key: ServantCohortContentKeys.statNeedsFollowUp,
                  value: '${summary?.needsEncouragementCount ?? 0}',
                  label: 'محتاجين متابعة',
                  semanticHint: 'اضغط لعرض المحتاجين متابعة',
                  onTap: () =>
                      onFilterSelected(ServantCohortFilter.needsFollowUp),
                ),
              ),
              if (!cohort.isServantsCohort)
                Expanded(
                  child: ServantStatCard(
                    key: ServantCohortContentKeys.statPendingRequests,
                    value: '$pendingRequestsCount',
                    label: 'طلبات مستنياك',
                    semanticHint: 'اضغط لفتح الطلبات',
                    onTap: onOpenRequests,
                  ),
                ),
            ],
          ),
          if (onEncourageAll case final encourageAll?) ...[
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              key: ServantCohortContentKeys.encourageAllButton,
              onPressed: state is ServantCohortEncouraging
                  ? null
                  : encourageAll,
              icon: const Icon(Symbols.favorite),
              label: Text(
                'شجّع الكل (${summary?.needsEncouragementCount ?? 0})',
              ),
            ),
          ],
          if (!cohort.isServantsCohort && onOpenLeaderboard != null) ...[
            const SizedBox(height: 12),
            Card.outlined(
              key: ServantCohortContentKeys.leaderboardCard,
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
                for (final option in ServantCohortFilter.values)
                  FilterChip(
                    key: ServantCohortContentKeys.filterChipFor(option),
                    selected: filter == option,
                    label: Text(option.label),
                    onSelected: (_) => onFilterSelected(option),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: switchDuration,
            switchInCurve: Easing.standard,
            switchOutCurve: Easing.standard,
            child: switch (state) {
              ServantCohortLoading() => const Padding(
                key: ServantCohortContentKeys.loading,
                padding: EdgeInsetsDirectional.all(32),
                child: Center(child: CircularProgressIndicator()),
              ),
              ServantCohortLoadFailed(:final error) =>
                CoreStatusView.retryableError(
                  key: ServantCohortContentKeys.loadFailed,
                  title: 'حصلت مشكلة في تحميل البيانات',
                  message: error.userMessage,
                  onRetry: onRefresh,
                ),
              final ServantCohortLoaded loaded
                  when loaded.filteredMembers.isEmpty =>
                CoreStatusView(
                  key: ServantCohortContentKeys.emptyFor(loaded.filter),
                  icon: Symbols.person_search,
                  title: 'مفيش حد في القائمة دي',
                  subtitle: 'جرّب تغيّر الفلتر أو تعمل تحديث.',
                ),
              final ServantCohortLoaded loaded => ServantCohortMembersCard(
                key: ServantCohortContentKeys.memberListFor(loaded.filter),
                members: loaded.filteredMembers,
                personOf: loaded.personOf,
                onMemberTap: onMemberTap,
              ),
            },
          ),
        ],
      ),
    );
  }
}

abstract final class ServantCohortContentKeys extends WidgetKeys {
  static const Key cohortSwitcher = ValueKey(
    (ServantCohortContentKeys, #cohortSwitcher),
  );
  static const Key notificationsButton = ValueKey(
    (ServantCohortContentKeys, #notificationsButton),
  );
  static const Key statMarkedToday = ValueKey(
    (ServantCohortContentKeys, #statMarkedToday),
  );
  static const Key statNeedsFollowUp = ValueKey(
    (ServantCohortContentKeys, #statNeedsFollowUp),
  );
  static const Key statPendingRequests = ValueKey(
    (ServantCohortContentKeys, #statPendingRequests),
  );
  static const Key encourageAllButton = ValueKey(
    (ServantCohortContentKeys, #encourageAllButton),
  );
  static const Key leaderboardCard = ValueKey(
    (ServantCohortContentKeys, #leaderboardCard),
  );
  static const Key loading = ValueKey((ServantCohortContentKeys, #loading));
  static const Key loadFailed = ValueKey(
    (ServantCohortContentKeys, #loadFailed),
  );

  static Key filterChipFor(ServantCohortFilter filter) =>
      ValueKey((ServantCohortContentKeys, #filterChipFor, filter));
  static Key emptyFor(ServantCohortFilter filter) =>
      ValueKey((ServantCohortContentKeys, #emptyFor, filter));
  static Key memberListFor(ServantCohortFilter filter) =>
      ValueKey((ServantCohortContentKeys, #memberListFor, filter));
}
