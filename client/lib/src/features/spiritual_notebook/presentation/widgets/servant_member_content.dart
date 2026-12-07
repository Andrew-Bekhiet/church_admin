import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A cohort member's progress on his page.
class ServantMemberContent extends StatelessWidget {
  final ResolvedPersonInfo person;
  final PersonSummary summary;
  final List<DayRangeItem> lastSevenDays;
  final int earnedMedals;
  final bool isSendingEncouragement;
  final bool encouragementSent;
  final Future<void> Function() onRefresh;

  /// Null hides «ابعتله تشجيع» (a servants cohort has no encouragement).
  final VoidCallback? onSendEncouragement;
  final VoidCallback onOpenMedals;
  final ValueChanged<String> onDaySelected;
  final ValueChanged<String> onCall;

  const ServantMemberContent({
    required this.person,
    required this.summary,
    required this.lastSevenDays,
    required this.earnedMedals,
    required this.isSendingEncouragement,
    required this.encouragementSent,
    required this.onRefresh,
    required this.onOpenMedals,
    required this.onDaySelected,
    required this.onCall,
    this.onSendEncouragement,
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
    final contact = summary.contact;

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
          if (onSendEncouragement case final send?) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              key: ServantMemberContentKeys.encourageButton,
              onPressed: isSendingEncouragement ? null : send,
              icon: const Icon(Symbols.favorite),
              label: Text(
                isSendingEncouragement ? 'جاري الإرسال...' : 'ابعتله تشجيع',
              ),
            ),
            AnimatedSwitcher(
              duration: switchDuration,
              switchInCurve: Easing.standard,
              switchOutCurve: Easing.standard,
              child: encouragementSent
                  ? Padding(
                      key: ServantMemberContentKeys.encouragementSentBanner,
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
                  : const SizedBox.shrink(),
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
                        '${summary.completeDaysLast7 ?? 0} من ٧ كاملين',
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  ServantWeekStrip(
                    days: lastSevenDays,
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
              key: ServantMemberContentKeys.medalsTile,
              leading: const CircleAvatar(
                child: Icon(Symbols.workspace_premium),
              ),
              title: Text('أوسمة ${person.firstName}'),
              subtitle: Text('$earnedMedals وسام مكتسب'),
              trailing: const Icon(Symbols.chevron_left),
              onTap: onOpenMedals,
            ),
          ),
          const SizedBox(height: 12),
          ServantMemberContactCard(
            lastCommunion: summary.lastCommunion,
            lastConfession: summary.lastConfession,
            birthDate: person.birthDate ?? contact?.birthDate,
            phone:
                person.phone ??
                contact?.phone ??
                contact?.fatherPhone ??
                contact?.motherPhone,
            onCall: onCall,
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

abstract final class ServantMemberContentKeys extends WidgetKeys {
  static const Key encourageButton = ValueKey(
    (ServantMemberContentKeys, #encourageButton),
  );
  static const Key encouragementSentBanner = ValueKey(
    (ServantMemberContentKeys, #encouragementSentBanner),
  );
  static const Key medalsTile = ValueKey(
    (ServantMemberContentKeys, #medalsTile),
  );
}
