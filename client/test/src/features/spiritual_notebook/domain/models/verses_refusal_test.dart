import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_field_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_refusal.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/verses_refusal_in_words.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  const key = 'v_0a0b0c0d';
  final week = RuleWeek.of(const [
    RuleWeekday(
      weekday: 0,
      items: [
        RuleItem(
          key: key,
          type: CoreItemType.check,
          target: 1,
          core: false,
          title: 'آيات',
          verses: DatedVerses(
            days: [
              DatedPassage(
                date: '2027-01-03',
                book: 'LEV',
                bookName: 'اللاويين',
                chapter: 14,
                fromVerse: 1,
                toVerse: 2,
              ),
            ],
          ),
        ),
      ],
    ),
  ]);

  setUpAll(() => initializeDateFormatting('ar_EG'));

  String? wordsFor(
    String problem, {
    String field = 'weekdays',
    int todayIn = 2027,
  }) => withClock(
    Clock.fixed(DateTime.utc(todayIn, 1, 1, 10)),
    () => VersesRefusal.firstIn([
      CoreFieldError(field: field, problems: [problem]),
    ])?.inWords(week, where: 'في فصل رابعة'),
  );

  const cases = {
    'weekday 0: $key 2027-01-03: there is no verse 16 in LEV 14':
        'اللاويين ١٤، يوم الأحد ٣ يناير: مفيش آية ١٦ في الإصحاح ده. '
        'افتح البند وعدّلها.',
    'weekday 0: $key 2027-01-03: verse 16 of Sirach 29 is printed on one '
            'line with verse 15: choose 15':
        'اللاويين ١٤، يوم الأحد ٣ يناير: الآية ١٦ مكتوبة في سطر واحد مع '
        'الآية ١٥، اختار ١٥.',
    'weekday 0: $key 2027-01-03 is before the rule, which starts on '
            '2027-01-10':
        'اللاويين ١٤، يوم الأحد ٣ يناير: اليوم ده قبل أول يوم في القانون '
        '(١٠ يناير). غيّر تاريخه أو شيله.',
    'weekday 0: $key: the verses start after the rule, on 2027-01-10':
        'اللاويين ١٤: الآيات دي بتبدأ بعد أول يوم للتعديل (١٠ يناير). '
        'غيّر أول يوم، أو شيل البند وضيفه من جديد.',
    '$key: at most 31 dates in all':
        'اللاويين ١٤: أقصى حاجة ٣١ يوم. شيل من الأيام.',
    'weekday 0: $key is not an item of the program':
        'اللاويين ١٤: ما اتحفظش. ممكن الآيات تكون مقفولة في فصل رابعة. '
        'شيل بند الآيات وتقدر تحفظ الباقي.',
    'weekday 0: $key needs a message of 1 to 200 characters, or none':
        'اللاويين ١٤: الآيات دي ما اتقبلتش. افتح البند وراجعها، أو شيله '
        'واحفظ الباقي.',
  };

  for (final MapEntry(key: problem, value: words) in cases.entries) {
    test('the Core saying «$problem» is told in words', () {
      expect(wordsFor(problem), words);
    });
  }

  test('a date and a first day of another year are said with it', () {
    expect(
      wordsFor(
        'weekday 0: $key 2027-01-03 is before the rule, which starts on '
        '2027-01-10',
        todayIn: 2026,
      ),
      'اللاويين ١٤، يوم الأحد ٣ يناير ٢٠٢٧: اليوم ده قبل أول يوم في القانون '
      '(١٠ يناير ٢٠٢٧). غيّر تاريخه أو شيله.',
    );
  });

  test('a problem about another item is not one about verses', () {
    expect(
      wordsFor('weekday 0: q_0a0b0c0d needs its question'),
      isNull,
    );
  });

  test('a problem with another field is not one about verses', () {
    expect(
      wordsFor('$key: at most 31 dates in all', field: 'effective_date'),
      isNull,
    );
  });

  test('verses the week no longer names are still told of', () {
    expect(
      wordsFor('v_ffffffff: at most 31 dates in all'),
      'الآيات: أقصى حاجة ٣١ يوم. شيل من الأيام.',
    );
  });
}
