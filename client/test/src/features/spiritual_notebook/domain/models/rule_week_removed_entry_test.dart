import 'package:church_admin/src/features/spiritual_notebook/application/rule_item_form_controller.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  const bible = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 3,
    core: true,
  );
  // Sunday, Tuesday, Thursday and Friday, Friday at its own target.
  final saved = RuleWeek.of([
    for (final (day, target) in [(0, 3), (2, 3), (4, 3), (5, 7)])
      RuleWeekday(
        weekday: day,
        items: [bible.copyWith(target: target)],
      ),
  ]);
  final removed = saved.withEdit(const RemoveRuleItem(bible));

  setUpAll(() => initializeDateFormatting('ar_EG'));

  RuleItemFormController open() => RuleItemFormController(
    entry: removed.entriesAsDraftOf(saved, offered: const [bible]).single,
  );

  group('A removed item', () {
    test('opens on the days it had', () {
      final form = open();

      expect(form.days.fieldValue, {
        CoreWeekday.sunday,
        CoreWeekday.tuesday,
        CoreWeekday.thursday,
        CoreWeekday.friday,
      });
      expect(form.target.fieldValue, isEmpty);
    });

    test('that was never in the rule opens on every day', () {
      final form = RuleItemFormController(
        entry: removed.entriesAsDraftOf(removed, offered: const [bible]).single,
      );

      expect(form.days.fieldValue, WeekdaySet.everyDay.days);
    });
  });
}
