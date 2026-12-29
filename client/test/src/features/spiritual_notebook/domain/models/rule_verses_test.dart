import 'dart:convert';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_passage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Json json(String text) => jsonDecode(text) as Json;

  RuleItem ruleItem(String verses, {String title = 'آيات'}) =>
      RuleItem.fromJson(
        json(
          '{"key": "v_0a0b0c0d", "type": "check", "target": 1, "core": false, '
          '"title": "$title", "verses": $verses}',
        ),
      );

  group('Reading the verses of an item', () {
    test('a split is read with everything the Core sends of it', () {
      final item = ruleItem('''
        {"mode": "split", "book": "MAT", "book_name": "إنجيل متى",
         "chapter": 5, "per_day": 4, "start_date": "2026-12-26",
         "message": "اقرا بهدوء", "remind_at": "07:00",
         "last_day": "2027-01-06"}
      ''');

      expect(
        item.verses,
        const SplitVerses(
          book: 'MAT',
          bookName: 'إنجيل متى',
          chapter: 5,
          perDay: 4,
          startDate: '2026-12-26',
          message: 'اقرا بهدوء',
          remindAt: '07:00',
          lastDay: '2027-01-06',
        ),
      );
    });

    test(
      'verses by day are read with their dates, and no hour or last day',
      () {
        final item = ruleItem('''
        {"mode": "by_day", "remind_at": null, "last_day": null, "days": [
          {"date": "2026-12-27", "book": "PSA", "book_name": "مزمور",
           "chapter": 23, "from_verse": 1, "to_verse": 3,
           "message": "احفظهم"}]}
      ''');

        expect(
          item.verses,
          const DatedVerses(
            days: [
              DatedPassage(
                date: '2026-12-27',
                book: 'PSA',
                bookName: 'مزمور',
                chapter: 23,
                fromVerse: 1,
                toVerse: 3,
                message: 'احفظهم',
              ),
            ],
          ),
        );
      },
    );

    test('a mode this version does not know keeps what was sent', () {
      final item = ruleItem('{"mode": "by_week", "weeks": [1, 2]}');

      expect(
        item.verses,
        const UnknownVerses({
          'mode': 'by_week',
          'weeks': [1, 2],
        }),
      );
    });

    test('a known mode in a shape this version cannot read is kept as sent, '
        'and reading it does not throw', () {
      const unreadDate =
          '{"mode": "by_day", "days": [{"date": "soon", "book": "PSA", '
          '"chapter": 1, "from_verse": 1, "to_verse": 2}]}';
      final wrong = [
        '{"mode": "split", "book": "MAT", "chapter": "5", "per_day": 4}',
        '{"mode": "by_day", "days": "soon"}',
        unreadDate,
        '{"mode": 7}',
      ];

      expect(
        [for (final verses in wrong) ruleItem(verses).verses?.toWriteJson()],
        [for (final verses in wrong) json(verses)],
      );
    });

    test("a day's item reads the verses of that day", () {
      final item = DayItem.fromJson(
        json('''
          {"key": "v_0a0b0c0d", "type": "check", "target": 1, "value": 0,
           "title": "إنجيل متى ٥: ١ لـ ٤",
           "verses": {"book": "MAT", "book_name": "إنجيل متى", "chapter": 5,
             "from_verse": 1, "to_verse": 4, "message": "اقرا بهدوء"}}
        '''),
      );

      expect(
        item.verses,
        const DayVerses(
          book: 'MAT',
          bookName: 'إنجيل متى',
          chapter: 5,
          fromVerse: 1,
          toVerse: 4,
          message: 'اقرا بهدوء',
        ),
      );
    });

    test("a day's verses this version cannot read are left out", () {
      final item = DayItem.fromJson(
        json('{"key": "v_0a0b0c0d", "verses": {"book": "MAT"}}'),
      );

      expect(item.verses, isNull);
    });

    test("items that differ only in their day's verses differ", () {
      DayItem reading(int toVerse) => DayItem.fromJson(
        json(
          '{"key": "v_0a0b0c0d", "verses": {"book": "MAT", "chapter": 5, '
          '"from_verse": 1, "to_verse": $toVerse}}',
        ),
      );

      expect(reading(4), isNot(reading(5)));
    });

    test('a verses item is among the numbers', () {
      expect(
        ruleItem('{"mode": "by_day", "days": []}').section,
        RuleItemSection.numbers,
      );
    });
  });

  group('The name of a verses item', () {
    const split = SplitVerses(
      book: 'MAT',
      bookName: 'إنجيل متى',
      chapter: 5,
      perDay: 4,
    );

    RuleItem unsaved(RuleVerses verses) => RuleItem(
      key: 'v_0a0b0c0d',
      type: CoreItemType.check,
      target: 1,
      core: false,
      verses: verses,
    );

    test("is the Core's title", () {
      final item = ruleItem(
        '{"mode": "split", "book": "MAT", "chapter": 5, "per_day": 4}',
        title: 'إنجيل متى ٥، ٤ آيات في اليوم',
      );

      expect(item.nameIn(t), 'إنجيل متى ٥، ٤ آيات في اليوم');
    });

    test('before a save is its book and chapter, and never a free item', () {
      final item = unsaved(split);

      expect((item.nameIn(t), item.detailIn(t)), ('إنجيل متى ٥', null));
    });

    test('before a save, by day, is that of its earliest date', () {
      const byDay = DatedVerses(
        days: [
          DatedPassage(
            date: '2026-12-29',
            book: 'PSA',
            bookName: 'مزمور',
            chapter: 23,
            fromVerse: 1,
            toVerse: 2,
          ),
          DatedPassage(
            date: '2026-12-27',
            book: 'MAT',
            bookName: 'إنجيل متى',
            chapter: 6,
            fromVerse: 1,
            toVerse: 2,
          ),
        ],
      );

      expect(unsaved(byDay).nameIn(t), 'إنجيل متى ٦');
    });
  });
}
