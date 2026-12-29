import 'package:church_admin/src/features/spiritual_notebook/application/rule_item_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const jesusPrayer = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 50,
    core: false,
  );
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );

  RuleItemFormController formOn(RuleEntry entry) {
    final form = RuleItemFormController(entry: entry);
    addTearDown(form.dispose);

    return form;
  }

  RuleEntry differingByDay() => HeldRuleEntry(
    RuleItemByDay({
      CoreWeekday.sunday: jesusPrayer,
      CoreWeekday.friday: jesusPrayer.copyWith(target: 9),
    }),
  );

  group('RuleItemFormController', () {
    test('a target typed where the days differ is for all days', () async {
      final form = formOn(differingByDay());

      form.target.setValue('۲۰');

      expect(
        await form.validatedEdit(),
        const SetRuleItem(jesusPrayer, null, target: 20),
      );
    });

    test('a target erased where the days differ leaves each its own', () async {
      final form = formOn(differingByDay());

      form.target
        ..setValue('20')
        ..setValue('');

      expect(await form.validatedEdit(), const SetRuleItem(jesusPrayer, null));
    });

    test('the same number typed in Latin digits is no new target', () async {
      final form = formOn(
        const HeldRuleEntry(RuleItemByDay({CoreWeekday.sunday: jesusPrayer})),
      );

      form.target.setValue('50');

      expect(await form.validatedEdit(), const SetRuleItem(jesusPrayer, null));
    });

    test('a word typed where the days differ gives no edit', () async {
      final form = formOn(differingByDay());

      form.target.setValue('كتير');

      expect(await form.validatedEdit(), isNull);
    });

    test('the highest target itself may be typed', () async {
      final form = formOn(const OfferedRuleEntry(jesusPrayer));

      form.target.setValue('1000');

      expect(
        await form.validatedEdit(),
        SetRuleItem(jesusPrayer, WeekdaySet.everyDay.days, target: 1000),
      );
    });

    test('a counted item not in the rule opens on its own target', () {
      final form = formOn(const OfferedRuleEntry(jesusPrayer));

      expect(form.target.fieldValue, '٥٠');
    });

    test('a blank target can be stepped both ways', () {
      final form = formOn(differingByDay());

      expect((form.canStepTarget(-1), form.canStepTarget(1)), (true, true));
    });

    test('a done-or-not item never sends a target', () async {
      final form = formOn(
        const HeldRuleEntry(RuleItemByDay({CoreWeekday.sunday: prime})),
      );

      form.target.setValue('5');

      expect(await form.validatedEdit(), const SetRuleItem(prime, null));
    });

    for (final typed in ['0', '1001', '2.5', '']) {
      test('the target «$typed» gives no edit', () async {
        final form = formOn(
          const HeldRuleEntry(RuleItemByDay({CoreWeekday.sunday: jesusPrayer})),
        );

        form.target.setValue(typed);

        expect(await form.validatedEdit(), isNull);
        expect(form.target.error, RuleItemError.targetOutOfRange);
      });
    }

    test('no day picked gives no edit', () async {
      final form = formOn(const OfferedRuleEntry(jesusPrayer));

      form.days.setValue(const {});

      expect(await form.validatedEdit(), isNull);
      expect(form.days.error, RuleItemError.noDay);
    });

    test('a step from differing days starts from the first target', () async {
      final form = formOn(differingByDay())..stepTarget(1);

      expect(
        await form.validatedEdit(),
        const SetRuleItem(jesusPrayer, null, target: 51),
      );
    });

    test('there is no step below one', () {
      final form = formOn(const OfferedRuleEntry(jesusPrayer));

      form.target.setValue('1');

      expect((form.canStepTarget(-1), form.canStepTarget(1)), (false, true));
    });

    test('there is no step above 10 chapters a day of a reading', () {
      final form = formOn(
        const OfferedRuleEntry(
          RuleItem(
            key: 'r_0000abcd',
            type: CoreItemType.count,
            target: 10,
            core: false,
            reading: ReadingSpec(
              book: 'ACT',
              bookName: 'أعمال الرسل',
              fromChapter: 1,
              toChapter: 28,
            ),
          ),
        ),
      );

      expect((form.canStepTarget(-1), form.canStepTarget(1)), (true, false));
    });

    test('there is no step above the highest target', () {
      final form = formOn(const OfferedRuleEntry(jesusPrayer));

      form.target.setValue('1000');

      expect((form.canStepTarget(-1), form.canStepTarget(1)), (true, false));
    });
  });
}
