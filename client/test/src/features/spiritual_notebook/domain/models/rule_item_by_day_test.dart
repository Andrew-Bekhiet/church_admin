import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_by_day_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const jesusPrayer = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 50,
    core: false,
  );

  RuleItemByDay on(Set<CoreWeekday> days) =>
      RuleItemByDay({for (final day in days) day: jesusPrayer});

  group('RuleItemByDay', () {
    for (final (days, words) in [
      (
        {
          CoreWeekday.sunday,
          CoreWeekday.monday,
          CoreWeekday.tuesday,
          CoreWeekday.wednesday,
          CoreWeekday.thursday,
          CoreWeekday.friday,
          CoreWeekday.saturday,
        },
        'كل يوم',
      ),
      (
        {
          CoreWeekday.sunday,
          CoreWeekday.monday,
          CoreWeekday.tuesday,
          CoreWeekday.wednesday,
          CoreWeekday.thursday,
        },
        'أيام الأسبوع',
      ),
      ({CoreWeekday.friday, CoreWeekday.saturday}, 'الويك إند'),
      ({CoreWeekday.sunday, CoreWeekday.wednesday}, 'أحد، أربع'),
    ]) {
      test('$days reads «$words»', () => expect(on(days).daysIn(t), words));
    }

    test('days held out of order read Sunday first', () {
      const grouped = RuleItemByDay({
        CoreWeekday.wednesday: jesusPrayer,
        CoreWeekday.sunday: jesusPrayer,
      });

      expect(grouped.daysIn(t), 'أحد، أربع');
    });

    test('one target every day reads as that number', () {
      expect(on({CoreWeekday.sunday, CoreWeekday.monday}).targetIn(t), '٥٠');
    });

    test('a target that differs by day reads from the least to the most', () {
      final grouped = RuleItemByDay({
        CoreWeekday.sunday: jesusPrayer.copyWith(target: 100),
        CoreWeekday.monday: jesusPrayer,
      });

      expect(grouped.targetIn(t), '٥٠ لـ ١٠٠');
    });

    test('each target is said once, with its days', () {
      final grouped = RuleItemByDay({
        for (final day in [
          CoreWeekday.sunday,
          CoreWeekday.monday,
          CoreWeekday.tuesday,
          CoreWeekday.wednesday,
          CoreWeekday.thursday,
        ])
          day: jesusPrayer,
        CoreWeekday.friday: jesusPrayer.copyWith(target: 9),
      });

      expect(grouped.targetsWithDaysIn(t), [
        '٥٠: أيام الأسبوع',
        '٩: جمعة',
      ]);
    });
  });

  group('RuleItemSection', () {
    for (final (key, type, section) in [
      ('prayer_terce', CoreItemType.check, RuleItemSection.prayers),
      ('jesus_prayer', CoreItemType.count, RuleItemSection.numbers),
      ('r_0000abcd', CoreItemType.check, RuleItemSection.numbers),
      ('q_00000001', CoreItemType.check, RuleItemSection.questions),
      ('fasting', CoreItemType.check, RuleItemSection.others),
      ('c_0a1b2c3d', CoreItemType.check, RuleItemSection.others),
      ('zz_new_kind', CoreItemType.check, RuleItemSection.others),
      ('zz_new_kind', CoreItemType.count, RuleItemSection.numbers),
    ]) {
      test('$key, a ${type.wireName} item, is in ${section.name}', () {
        final item = RuleItem(key: key, type: type, target: 1, core: false);

        expect(item.section, section);
      });
    }
  });
}
