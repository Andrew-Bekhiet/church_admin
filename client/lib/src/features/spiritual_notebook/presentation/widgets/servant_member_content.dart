import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_tree_stage_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/person_answers_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_art.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_contact_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_privacy_line.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_rule_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_stat_card_row.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_tree_status_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/tree_snapshot_named_by_stages.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A cohort member's progress on his page. Its cards are the light card:
/// the theme's tan card hides their secondary lines.
class ServantMemberContent extends StatelessWidget {
  static const double _medalArtSize = 40;

  // The size a button gives its icon.
  static const double _iconSize = 18;

  final ResolvedPersonInfo person;
  final PersonSummary summary;

  /// The program's tree stages: they name his tree, which his summary
  /// sends without a shape, as his row in the class list names it.
  final List<ProgramTreeStageDef> treeStages;
  final List<DayRangeItem> lastSevenDays;
  final MedalCollection medals;
  final bool isSendingEncouragement;
  final bool encouragementSent;

  /// Where his rule comes from, for «قانونه الروحي»; none while it is not
  /// read.
  final String? ruleSummary;

  final PersonAnswersState answers;
  final VoidCallback onRetryAnswers;
  final VoidCallback onOpenAnswers;
  final Future<void> Function() onRefresh;

  /// Null hides «ابعتله تشجيع» (a servants cohort has no encouragement).
  final VoidCallback? onSendEncouragement;
  final VoidCallback onOpenMedals;

  final VoidCallback onOpenRule;
  final String? levelName;
  final bool isSavingLevel;

  /// Null when the servant may not set it.
  final VoidCallback? onEditLevel;
  final ValueChanged<String> onDaySelected;

  /// The day whose marks are being read.
  final String? openingDay;
  final ValueChanged<String> onCall;

  const ServantMemberContent({
    required this.person,
    required this.summary,
    required this.lastSevenDays,
    required this.medals,
    required this.isSendingEncouragement,
    required this.encouragementSent,
    required this.onRefresh,
    required this.onOpenMedals,
    required this.onDaySelected,
    required this.onCall,
    required this.onOpenRule,
    required this.answers,
    required this.onRetryAnswers,
    required this.onOpenAnswers,
    this.treeStages = const [],
    this.isSavingLevel = false,
    this.openingDay,
    this.ruleSummary,
    this.levelName,
    this.onEditLevel,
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
          ServantTreeStatusCard(
            key: ServantMemberContentKeys.tree,
            tree: summary.tree?.namedBy(treeStages),
            stages: treeStages,
          ),
          const SizedBox(height: 12),
          ServantStatCardRow(
            key: ServantMemberContentKeys.stats,
            cards: [
              ServantStatCard(
                value: (summary.streak ?? 0).inArabicDigits,
                label: 'سلسلة الأيام',
              ),
              ServantStatCard(
                value: summary.levelAndPart.level.inArabicDigits,
                label: 'المستوى (ج${summary.levelAndPart.part.inArabicDigits})',
              ),
              ServantStatCard(
                value: (summary.medals ?? 0).inArabicDigits,
                label: 'وسام',
                semanticHint: 'اضغط لعرض الأوسمة',
                onTap: onOpenMedals,
              ),
            ],
          ),
          if (onSendEncouragement case final send?) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              key: ServantMemberContentKeys.encourageButton,
              onPressed: isSendingEncouragement || isSavingLevel ? null : send,
              icon: isSendingEncouragement
                  ? const ServantInlineProgress(
                      progressKey: ServantMemberContentKeys.encourageProgress,
                      dimension: _iconSize,
                    )
                  : const Icon(Symbols.favorite),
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
          const SizedBox(height: 12),
          Card.outlined(
            key: ServantMemberContentKeys.lastSevenDays,
            color: colorScheme.surfaceContainerLowest,
            child: Padding(
              padding: const EdgeInsetsDirectional.symmetric(
                horizontal: 4,
                vertical: 14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 10,
                    ),
                    child: Row(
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
                          '${(summary.completeDaysLast7 ?? 0).inArabicDigits} '
                          'من ٧ كاملين',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ServantWeekStrip(
                    days: lastSevenDays,
                    daySemanticHint: 'اضغط لعرض علامات اليوم',
                    onDaySelected: onDaySelected,
                    busyDay: openingDay,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          // While they are read, their card's shape holds the place.
          if (answers is! PersonAnswersHidden) ...[
            PersonAnswersCard(
              state: answers,
              onRetry: onRetryAnswers,
              onOpenAll: onOpenAnswers,
            ),
            const SizedBox(height: 12),
          ],
          ServantMemberRuleCard(summary: ruleSummary, onTap: onOpenRule),
          const SizedBox(height: 12),
          ServantLevelCard(
            level: summary.levelAndPart.level,
            part: summary.levelAndPart.part,
            levelName: levelName,
            isSaving: isSavingLevel,
            isEditEnabled: !isSendingEncouragement && !isSavingLevel,
            onEdit: onEditLevel,
          ),
          const SizedBox(height: 12),
          Card.outlined(
            color: colorScheme.surfaceContainerLowest,
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              key: ServantMemberContentKeys.medalsTile,
              leading: ServantMedalArt(
                medal: medals.lastEarned,
                size: _medalArtSize,
              ),
              title: Text(
                medals.lastEarned?.definition.title ??
                    'أوسمة ${person.firstName}',
              ),
              subtitle: Text(
                medals.summaryInWords,
                key: ServantMemberContentKeys.medalsSummary,
              ),
              trailing: const Icon(Symbols.chevron_forward),
              onTap: onOpenMedals,
            ),
          ),
          const SizedBox(height: 12),
          ServantMemberContactCard(
            key: ServantMemberContentKeys.contact,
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
          ServantMemberPrivacyLine(
            key: ServantMemberContentKeys.privacyLine,
            showsAnswers: answers.isShownOnPage,
          ),
        ],
      ),
    );
  }
}

abstract final class ServantMemberContentKeys extends WidgetKeys {
  static const Key tree = ValueKey((ServantMemberContentKeys, #tree));
  static const Key stats = ValueKey((ServantMemberContentKeys, #stats));
  static const Key lastSevenDays = ValueKey(
    (ServantMemberContentKeys, #lastSevenDays),
  );
  static const Key contact = ValueKey((ServantMemberContentKeys, #contact));
  static const Key privacyLine = ValueKey(
    (ServantMemberContentKeys, #privacyLine),
  );
  static const Key encourageButton = ValueKey(
    (ServantMemberContentKeys, #encourageButton),
  );
  static const Key encourageProgress = ValueKey(
    (ServantMemberContentKeys, #encourageProgress),
  );
  static const Key encouragementSentBanner = ValueKey(
    (ServantMemberContentKeys, #encouragementSentBanner),
  );
  static const Key medalsTile = ValueKey(
    (ServantMemberContentKeys, #medalsTile),
  );

  /// «٢ من ١٤ وسام · الجاي: …».
  static const Key medalsSummary = ValueKey(
    (ServantMemberContentKeys, #medalsSummary),
  );
}
