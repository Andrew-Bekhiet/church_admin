import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class ServantChildContent extends StatelessWidget {
  final CoreCohort cohort;
  final ResolvedPersonInfo person;
  final ServantChildState state;
  final PersonSummary summary;
  final Future<void> Function() onRefresh;
  final VoidCallback onSendEncouragement;
  final VoidCallback onOpenMedals;
  final ValueChanged<String> onDaySelected;

  const ServantChildContent({
    required this.cohort,
    required this.person,
    required this.state,
    required this.summary,
    required this.onRefresh,
    required this.onSendEncouragement,
    required this.onOpenMedals,
    required this.onDaySelected,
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
    final phone =
        person.phone ??
        summary.contact?.phone ??
        summary.contact?.fatherPhone ??
        summary.contact?.motherPhone;
    final birthDate = person.birthDate ?? summary.contact?.birthDate;

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 28,
        ),
        children: [
          ServantTreeStatusCard(tree: summary.tree),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: ServantStatCard(
                  value: '${summary.streak ?? 0}',
                  label: 'سلسلة الأيام',
                ),
              ),
              Expanded(
                child: ServantStatCard(
                  value: '${summary.level ?? 1}',
                  label: 'المستوى (ج${summary.part ?? 1})',
                ),
              ),
              Expanded(
                child: ServantStatCard(
                  value: '${summary.medals ?? 0}',
                  label: 'وسام',
                  semanticHint: 'اضغط لعرض الأوسمة',
                  onTap: onOpenMedals,
                ),
              ),
            ],
          ),
          if (!cohort.isServantsCohort) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: state.isSendingEncouragement
                  ? null
                  : onSendEncouragement,
              icon: const Icon(Symbols.favorite),
              label: Text(
                state.isSendingEncouragement
                    ? 'جاري الإرسال...'
                    : 'ابعتله تشجيع',
              ),
            ),
            AnimatedSwitcher(
              duration: switchDuration,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: state.encouragementSent
                  ? Padding(
                      key: const ValueKey('sent'),
                      padding: const EdgeInsetsDirectional.only(top: 8),
                      child: Semantics(
                        liveRegion: true,
                        child: Card.filled(
                          color: notebookColors.successContainer,
                          child: Padding(
                            padding: const EdgeInsetsDirectional.all(12),
                            child: Text(
                              'اتبعتت لـ ${person.firstName}، هتوصله في الإشعارات',
                              style: textTheme.bodySmall?.copyWith(
                                color: notebookColors.onSuccessContainer,
                              ),
                            ),
                          ),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('not_sent')),
            ),
          ],
          const SizedBox(height: 14),
          Card.outlined(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'آخر ٧ أيام',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '${summary.completeDaysLastWeek ?? 0} من ٧ كاملين',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  ServantWeekStrip(
                    days: state.last7Days,
                    daySemanticHint: 'اضغط لعرض علامات اليوم',
                    onDaySelected: onDaySelected,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card.outlined(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Symbols.workspace_premium),
              ),
              title: Text('أوسمة ${person.firstName}'),
              subtitle: Text(
                '${state.medals?.earned.length ?? summary.medals ?? 0} وسام مكتسب',
              ),
              trailing: const Icon(Symbols.chevron_left),
              onTap: onOpenMedals,
            ),
          ),
          const SizedBox(height: 12),
          ServantChildContactCard(
            lastCommunion: summary.lastCommunion,
            lastConfession: summary.lastConfession,
            birthDate: birthDate,
            phone: phone,
          ),
          const SizedBox(height: 12),
          Row(
            spacing: 8,
            children: [
              Icon(Symbols.lock, size: 16, color: colorScheme.onSurfaceVariant),
              Expanded(
                child: Text(
                  'مش بتشوف كتابته ولا خزنته ولا مراجعة نفسه.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
