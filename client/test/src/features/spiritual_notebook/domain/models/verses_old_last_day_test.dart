import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_verses_in_words.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 27);
  const later = CairoDay(year: 2027, month: 1, day: 30);
  const split = RuleItem(
    key: 'v_0a0b0c0d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    verses: SplitVerses(
      book: 'MAT',
      bookName: 'إنجيل متى',
      chapter: 5,
      perDay: 4,
      startDate: '2026-12-13',
      lastDay: '2026-12-31',
    ),
  );

  final draft = EditedGroupRuleDraft.of(
    GroupRule.fromJson({
      'id': 'rule-1',
      'cohort_id': 'cohort-1',
      'cohort_name': 'فصل رابعة',
      'audiences': ['members'],
      'mode': 'add',
      'starts_on': '2026-12-01',
      'ends_on': '2026-12-31',
      'can_edit': true,
      'reaches': 28,
      'current': {
        'effective_date': '2026-12-01',
        'weekdays': [
          {
            'weekday': 0,
            'items': [
              {
                ...split.toWriteJson(),
                'verses': {
                  ...?split.verses?.toWriteJson(),
                  'last_day': '2026-12-31',
                },
              },
            ],
          },
        ],
      },
      'next': null,
    }),
    today: today,
    programItems: const [],
  );

  String? saidUnder(List<RuleEntry> entries) =>
      entries.single.item.verses?.detailFrom(today);

  setUpAll(() => initializeDateFormatting('ar_EG'));

  group('The last day of a split the Core counted', () {
    test('is said while the rule keeps its dates', () {
      expect(saidUnder(draft.entries), '٤ آيات في اليوم، لحد ٣١ ديسمبر');
    });

    for (final (change, changed) in [
      ('its end moves later', draft.copyWith(endsOn: () => later)),
      ('it is left open', draft.copyWith(endsOn: () => null)),
      ('its first day moves', draft.copyWith(startsOn: later)),
    ]) {
      test('is not said once $change', () {
        expect(saidUnder(changed.entries), '٤ آيات في اليوم');
      });
    }
  });
}
