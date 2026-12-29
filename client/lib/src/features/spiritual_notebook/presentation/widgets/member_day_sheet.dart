import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/day_answers.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_answers_status.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_mark_row.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/member_day_question_row.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_section_title.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class MemberDaySheet extends StatelessWidget {
  final DayView day;

  /// None where questions are off: the marks are then one list.
  final DayAnswers? answers;
  final List<CoreCohort> knownCohorts;
  final VoidCallback? onRetry;

  const MemberDaySheet({
    required this.day,
    required this.answers,
    this.knownCohorts = const [],
    this.onRetry,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final bySection = day.items.groupListsBy((item) => item.section);

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsetsDirectional.only(
        start: 16,
        end: 16,
        bottom: 24,
      ),
      children: [
        Text(
          texts.notebookClass.memberDay.title(
            date:
                CairoDay.tryParseWire(day.day)?.dayNameAndMonth ??
                day.day.leftToRightDate,
          ),
          key: MemberDaySheetKeys.title,
          style: TextTheme.of(context).titleLarge,
        ),
        const SizedBox(height: 12),
        if (answers case final answers?) ...[
          for (final section in RuleItemSection.values)
            if (bySection[section] case final items?) ...[
              RuleSectionTitle(
                key: MemberDaySheetKeys.sectionFor(section),
                title: texts.notebookRules.itemSection(section: section),
              ),
              if (section == RuleItemSection.questions) ...[
                MemberDayAnswersStatus(answers: answers, onRetry: onRetry),
                for (final item in items)
                  MemberDayQuestionRow(
                    key: MemberDaySheetKeys.questionFor(item.key),
                    item: item,
                    answer: answers.found.firstWhereOrNull(
                      (answer) => answer.itemKey == item.key,
                    ),
                  ),
              ] else
                for (final item in items)
                  MemberDayMarkRow(item: item, knownCohorts: knownCohorts),
              const SizedBox(height: 12),
            ],
        ] else
          for (final item in day.items)
            MemberDayMarkRow(item: item, knownCohorts: knownCohorts),
      ],
    );
  }
}

abstract final class MemberDaySheetKeys extends WidgetKeys {
  static const Key title = ValueKey((MemberDaySheetKeys, #title));

  static Key sectionFor(RuleItemSection section) =>
      ValueKey((MemberDaySheetKeys, #sectionFor, section));
  static Key questionFor(String itemKey) =>
      ValueKey((MemberDaySheetKeys, #questionFor, itemKey));
}
