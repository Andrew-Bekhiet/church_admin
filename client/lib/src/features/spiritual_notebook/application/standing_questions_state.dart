import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_questions_changes.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:equatable/equatable.dart';

class StandingQuestionsState extends Equatable {
  /// The rule's week as saved: a question removed before comes back as it
  /// is there.
  final RuleWeek saved;

  /// The rule's week as the screen was opened on it, and as it is now.
  final RuleWeek opened;
  final RuleWeek week;

  /// Each question switched off here, as it was.
  final Map<String, RuleItemByDay> turnedOff;

  final Set<String> withoutDays;

  final List<NewQuestionItem> written;

  StandingQuestionsChanges get changes => StandingQuestionsChanges(
    edits: [
      for (final key in {
        for (final grouped in [...opened.items, ...week.items]) grouped.key,
      })
        ...switch ((opened.itemWith(key), week.itemWith(key))) {
          (final before?, null) => [
            RemoveRuleItem(before.onFirstDay),
          ],
          (final before, final after?) when after != before => [
            if (after.onFirstDay.question case final question?)
              SetRuleQuestion(after.onFirstDay, question, after.days),
          ],
          _ => const [],
        },
    ],
    written: written,
  );

  bool get hasUnsavedChanges => withoutDays.isNotEmpty || !changes.isEmpty;

  @override
  List<Object?> get props => [
    saved,
    opened,
    week,
    turnedOff,
    withoutDays,
    written,
  ];

  const StandingQuestionsState({
    required this.saved,
    required this.opened,
    required this.week,
    this.turnedOff = const {},
    this.withoutDays = const {},
    this.written = const [],
  });

  /// With the days and the question it had before, when it had any.
  StandingQuestionsState switchedOn(StandingQuestion question) {
    if (week.itemWith(question.key) != null) return this;
    final before = turnedOff[question.key] ?? saved.itemWith(question.key);

    return _copyWith(
      week: week.withEdit(
        SetRuleItem(
          before?.onFirstDay ?? question.item,
          before?.days ?? WeekdaySet.everyDay.days,
        ),
      ),
    );
  }

  StandingQuestionsState switchedOff(StandingQuestion question) {
    final held = week.itemWith(question.key);
    if (held == null) return this;

    return _copyWith(
      week: week.withEdit(RemoveRuleItem(held.onFirstDay)),
      turnedOff: {...turnedOff, question.key: held},
      withoutDays: withoutDays.difference({question.key}),
    );
  }

  /// With no day it would be off: that is the switch's to say.
  StandingQuestionsState withDays(
    StandingQuestion question,
    Set<CoreWeekday> days,
  ) {
    final held = week.itemWith(question.key);
    if (held == null) return this;
    if (days.isEmpty) {
      return _copyWith(withoutDays: {...withoutDays, question.key});
    }

    return _copyWith(
      week: week.withEdit(SetRuleItem(held.onFirstDay, days)),
      withoutDays: withoutDays.difference({question.key}),
    );
  }

  StandingQuestionsState withQuestion(
    StandingQuestion question,
    RuleQuestion asked,
  ) => _copyWith(week: week.withQuestion(question.key, asked));

  StandingQuestionsState withWritten(NewQuestionItem item) =>
      _copyWith(written: [...written, item]);

  /// Only [item] itself, so that a second tap on it finds nothing.
  StandingQuestionsState withoutWritten(NewQuestionItem item) => _copyWith(
    written: [
      for (final held in written)
        if (!identical(held, item)) held,
    ],
  );

  StandingQuestionsState _copyWith({
    RuleWeek? week,
    Map<String, RuleItemByDay>? turnedOff,
    Set<String>? withoutDays,
    List<NewQuestionItem>? written,
  }) => StandingQuestionsState(
    saved: saved,
    opened: opened,
    week: week ?? this.week,
    turnedOff: turnedOff ?? this.turnedOff,
    withoutDays: withoutDays ?? this.withoutDays,
    written: written ?? this.written,
  );
}
