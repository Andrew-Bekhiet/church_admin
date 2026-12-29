import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/end_group_rule_dialog.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 10);
  const tomorrow = CairoDay(year: 2026, month: 12, day: 11);
  final beforeMidnight = DateTime.utc(2026, 12, 10, 21, 59);
  final afterMidnight = DateTime.utc(2026, 12, 10, 22, 1);
  const open = ValueKey(#open);
  GroupRule ruleEnding(String? endsOn, {String startsOn = '2026-12-01'}) =>
      GroupRule(
        id: 'rule-1',
        endsOn: endsOn,
        cohortId: 'cohort-1',
        cohortName: 'إعدادي وثانوي بنين وبنات مار مرقس',
        audiences: const [GroupAudience.members],
        mode: GroupRuleMode.add,
        startsOn: startsOn,
        canEdit: true,
        reaches: 28,
        current: const GroupRuleVersion(
          effectiveDate: '2026-12-01',
          weekdays: [],
        ),
      );

  late List<CairoDay?> answers;
  late DateTime now;

  setUp(() {
    answers = [];
    now = beforeMidnight;
  });

  void testAtClock(String description, WidgetTesterCallback body) =>
      testWidgets(
        description,
        (tester) => withClock(Clock(() => now), () => body(tester)),
      );

  Future<void> openDialog(
    WidgetTester tester, {
    String? endsOn,
    String startsOn = '2026-12-01',
  }) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: open,
          onPressed: () async => answers.add(
            await EndGroupRuleDialog.show(
              context,
              rule: ruleEnding(endsOn, startsOn: startsOn),
            ),
          ),
          child: const SizedBox.square(dimension: 48),
        ),
      ),
    );
    await tester.tapKey(open);
  }

  // A second real tap never arrives here, as the navigator absorbs pointers
  // once a route changes, so what the tap runs is run twice.
  Future<void> activateTwice(
    WidgetTester tester,
    VoidCallback? activate,
  ) async {
    activate?.call();
    activate?.call();
    await tester.pumpAndSettle();
  }

  VoidCallback? pressOf(WidgetTester tester, Key button) =>
      tester.widget<ButtonStyleButton>(find.byKey(button)).onPressed;

  VoidCallback? tapOf(WidgetTester tester, Key row) =>
      tester.widget<ListTile>(find.byKey(row)).onTap;

  Future<void> pickInCalendar(WidgetTester tester, DateTime day) async {
    await tester.tapKey(EndGroupRuleDialogKeys.otherDay);
    Navigator.of(tester.element(find.byType(DatePickerDialog))).pop(day);
    await tester.pumpAndSettle();
  }

  testAtClock('a day picked in the calendar is handed back', (tester) async {
    await openDialog(tester);

    await pickInCalendar(tester, DateTime(2026, 12, 15));

    expect(answers, [const CairoDay(year: 2026, month: 12, day: 15)]);
  });

  testAtClock('a second tap on «النهارده آخر يوم» closes the dialog alone', (
    tester,
  ) async {
    await openDialog(tester);

    await activateTwice(tester, tapOf(tester, EndGroupRuleDialogKeys.today));

    expect(find.byKey(open), findsOneWidget);
    expect(answers, [today]);
  });

  testAtClock('a second tap on «إلغاء» closes the dialog alone', (
    tester,
  ) async {
    await openDialog(tester);

    await activateTwice(
      tester,
      pressOf(tester, EndGroupRuleDialogKeys.cancel),
    );

    expect(find.byKey(open), findsOneWidget);
    expect(answers, [null]);
  });

  testAtClock('a second tap on another day opens one calendar', (
    tester,
  ) async {
    await openDialog(tester);

    await activateTwice(
      tester,
      tapOf(tester, EndGroupRuleDialogKeys.otherDay),
    );
    Navigator.of(tester.element(find.byType(DatePickerDialog).last)).pop();
    await tester.pumpAndSettle();

    expect(find.byType(DatePickerDialog), findsNothing);
  });

  testAtClock('«النهارده آخر يوم» tapped after midnight means the new day', (
    tester,
  ) async {
    await openDialog(tester);
    now = afterMidnight;

    await tester.tapKey(EndGroupRuleDialogKeys.today);

    expect(answers, [tomorrow]);
  });

  testAtClock('the calendar offers no day after the one the rule ends on', (
    tester,
  ) async {
    await openDialog(tester, endsOn: '2026-12-12');

    await tester.tapKey(EndGroupRuleDialogKeys.otherDay);

    expect(
      tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).lastDate,
      DateTime(2026, 12, 12),
    );
  });

  testAtClock('it scrolls on a narrow phone with large text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 480)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openDialog(tester);

    await tester.tapKey(EndGroupRuleDialogKeys.today);

    expect(tester.takeException(), isNull);
    expect(answers, [today]);
  });
  testAtClock('a rule not started yet is not offered today, and its calendar '
      'begins on its first day', (tester) async {
    await openDialog(tester, startsOn: '2026-12-20');
    final offersToday = find.byKey(EndGroupRuleDialogKeys.today);
    expect(offersToday, findsNothing);

    await tester.tapKey(EndGroupRuleDialogKeys.otherDay);

    expect(
      tester.widget<DatePickerDialog>(find.byType(DatePickerDialog)).firstDate,
      DateTime(2026, 12, 20),
    );
  });
}
