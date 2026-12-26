import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const jesusPrayer = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 50,
    core: false,
  );

  GroupedRuleItem on(Set<int> days) =>
      GroupedRuleItem({for (final day in days) day: jesusPrayer});

  group('GroupedRuleItem', () {
    for (final (days, words) in [
      ({0, 1, 2, 3, 4, 5, 6}, 'كل يوم'),
      ({0, 1, 2, 3, 4}, 'أيام الأسبوع'),
      ({5, 6}, 'الويك إند'),
      ({0, 3}, 'أحد، أربع'),
    ]) {
      test('$days reads «$words»', () => expect(on(days).daysInWords, words));
    }

    test('days held out of order read Sunday first', () {
      const grouped = GroupedRuleItem({3: jesusPrayer, 0: jesusPrayer});

      expect(grouped.daysInWords, 'أحد، أربع');
    });

    test('one target every day reads as that number', () {
      expect(on({0, 1}).targetInWords, '٥٠');
    });

    test('a target that differs by day reads from the least to the most', () {
      final grouped = GroupedRuleItem({
        0: jesusPrayer.copyWith(target: 100),
        1: jesusPrayer,
      });

      expect(grouped.targetInWords, '٥٠ لـ ١٠٠');
    });

    test('each target is said once, with its days', () {
      final grouped = GroupedRuleItem({
        for (final day in [0, 1, 2, 3, 4]) day: jesusPrayer,
        5: jesusPrayer.copyWith(target: 9),
      });

      expect(grouped.targetsWithDaysInWords, [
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
      test('$key, a ${type.wireName} item, is in «${section.label}»', () {
        final item = RuleItem(key: key, type: type, target: 1, core: false);

        expect(item.section, section);
      });
    }
  });
}
