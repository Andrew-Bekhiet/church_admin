import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft_problem.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_draft_words.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 27);
  const itemKey = 'v_0a0b0c0d';
  const prayer = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );

  DatedPassage passage(String date) => DatedPassage(
    date: date,
    book: 'MAT',
    bookName: 'إنجيل متى',
    chapter: 5,
    fromVerse: 1,
    toVerse: 4,
  );

  RuleItem verses(List<String> dates) => RuleItem(
    key: itemKey,
    type: CoreItemType.check,
    target: 1,
    core: false,
    verses: DatedVerses(days: [for (final date in dates) passage(date)]),
  );

  GroupRuleDraft withVerses(GroupRuleDraft draft, List<String> dates) {
    final item = verses(dates);
    final chosen = item.verses;

    return draft.withItemEdit(
      SetRuleVerses(
        item,
        chosen ?? const DatedVerses(days: []),
        days: chosen?.weekdaysAmong(const {}, held: const {}) ?? const {},
      ),
    );
  }

  NewGroupRuleDraft newDraft({CairoDay? endsOn}) => NewGroupRuleDraft(
    audiences: const [GroupAudience.members],
    canChooseAudience: false,
    today: today,
    mode: GroupRuleMode.add,
    startsOn: today,
    endsOn: endsOn,
    weekAsRead: RuleWeek.of(const []),
    programItems: const [prayer],
  );

  /// A rule that holds verses on 20 December, past, and on 30 December.
  EditedGroupRuleDraft editedDraft({String? endsOn}) {
    Json day(int weekday, List<String> dates) => {
      'weekday': weekday,
      'items': [
        if (dates.isNotEmpty) verses(dates).toWriteJson(),
      ],
    };

    return EditedGroupRuleDraft.of(
      GroupRule.fromJson({
        'id': 'rule-1',
        'cohort_id': 'cohort-1',
        'cohort_name': 'فصل رابعة',
        'audiences': ['members'],
        'mode': 'add',
        'starts_on': '2026-12-01',
        'ends_on': endsOn,
        'can_edit': true,
        'reaches': 28,
        'current': {
          'effective_date': '2026-12-01',
          'weekdays': [
            day(0, ['2026-12-20']),
            day(3, ['2026-12-30']),
          ],
        },
        'next': null,
      }),
      today: today,
      programItems: const [prayer],
    );
  }

  setUpAll(() => initializeDateFormatting('ar_EG'));

  group("A class's rule with verses chosen by day", () {
    const lastDay = CairoDay(year: 2027, month: 1, day: 10);
    const laterStart = CairoDay(year: 2027, month: 1, day: 3);

    test('is saved while every date is within its days, both ends too', () {
      final draft = withVerses(newDraft(endsOn: lastDay), [
        '2026-12-27',
        '2027-01-10',
      ]);

      expect(draft.problem, isNull);
    });

    test('cannot be saved once its last day moves before a date', () {
      final draft = withVerses(newDraft(), [
        '2026-12-28',
        '2027-01-12',
      ]).copyWith(endsOn: () => lastDay);

      expect(draft.problem, GroupRuleDraftProblem.versesOutsideDates);
      expect(
        draft.problemInWords(GroupRuleDraftProblem.versesOutsideDates),
        'إنجيل متى ٥: يوم ١٢ يناير ٢٠٢٧ بعد آخر يوم في القانون. '
        'غيّر تاريخه أو شيله، أو غيّر آخر يوم.',
      );
    });

    test('cannot be saved once its first day moves past a new date', () {
      final draft = withVerses(newDraft(), [
        '2026-12-28',
        '2027-01-05',
      ]).copyWith(startsOn: laterStart);

      expect(draft.problem, GroupRuleDraftProblem.versesOutsideDates);
      expect(
        draft.problemInWords(GroupRuleDraftProblem.versesOutsideDates),
        'إنجيل متى ٥: يوم ٢٨ ديسمبر قبل أول يوم في القانون. '
        'غيّر تاريخه أو شيله، أو غيّر أول يوم.',
      );
    });

    test('keeps the past dates it already holds', () {
      final draft = editedDraft().copyWith(startsOn: laterStart);

      expect(draft.problem, isNull);
    });

    test('cannot be saved with a held date moved before the first day', () {
      final draft = withVerses(
        editedDraft(),
        ['2026-12-21', '2026-12-30'],
      );

      expect(draft.problem, GroupRuleDraftProblem.versesOutsideDates);
    });

    test('cannot be saved with a held date after a new last day', () {
      final draft = editedDraft().copyWith(endsOn: () => today);

      expect(draft.problem, GroupRuleDraftProblem.versesOutsideDates);
    });
  });

  group('A rule that already ends before a date it holds', () {
    const addedPrayer = SetRuleItem(prayer, {
      CoreWeekday.sunday,
      CoreWeekday.monday,
      CoreWeekday.tuesday,
      CoreWeekday.wednesday,
      CoreWeekday.thursday,
      CoreWeekday.friday,
      CoreWeekday.saturday,
    });

    test('is saved after another edit', () {
      final draft = editedDraft(
        endsOn: '2026-12-28',
      ).withItemEdit(addedPrayer);

      expect(draft.problem, isNull);
    });

    test('is saved when its end moves later, still before that date', () {
      final draft = editedDraft(endsOn: '2026-12-28').copyWith(
        endsOn: () => const CairoDay(year: 2026, month: 12, day: 29),
      );

      expect(draft.problem, isNull);
    });

    test('cannot take a new date after its end', () {
      final draft = withVerses(editedDraft(endsOn: '2026-12-28'), [
        '2026-12-30',
        '2027-01-05',
      ]);

      expect(draft.problem, GroupRuleDraftProblem.versesOutsideDates);
    });
  });

  test('a held date cannot be cut off by an end moved earlier', () {
    final draft = editedDraft(
      endsOn: '2027-01-05',
    ).copyWith(endsOn: () => const CairoDay(year: 2026, month: 12, day: 28));

    expect(draft.problem, GroupRuleDraftProblem.versesOutsideDates);
  });

  test("an edit's words name the day the change starts", () {
    final draft = withVerses(editedDraft(), ['2026-12-21', '2026-12-30']);

    expect(
      draft.problemInWords(GroupRuleDraftProblem.versesOutsideDates),
      'إنجيل متى ٥: يوم ٢١ ديسمبر قبل اليوم اللي التعديل بيبدأ منه. '
      'غيّر تاريخه أو شيله، أو غيّر يوم البداية.',
    );
  });
}
