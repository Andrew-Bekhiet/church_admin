import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 10);
  const open = Key('open');
  const rule = GroupRule(
    id: 'rule-1',
    cohortId: 'cohort-1',
    cohortName: 'إعدادي وثانوي بنين وبنات مار مرقس',
    audiences: [GroupAudience.members],
    mode: GroupRuleMode.add,
    startsOn: '2026-12-01',
    canEdit: true,
    reaches: 28,
    current: GroupRuleVersion(effectiveDate: '2026-12-01', weekdays: []),
  );

  late List<CairoDay?> answers;

  setUp(() => answers = []);

  Future<void> openDialog(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: open,
          onPressed: () async => answers.add(
            await EndGroupRuleDialog.show(context, rule: rule, today: today),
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

  testWidgets('a day picked in the calendar is asked about first', (
    tester,
  ) async {
    await openDialog(tester);
    await tester.tapKey(EndGroupRuleDialogKeys.otherDay);
    Navigator.of(
      tester.element(find.byType(DatePickerDialog)),
    ).pop(DateTime(2026, 12, 15));
    await tester.pumpAndSettle();
    final beforeConfirm = [...answers];

    await tester.tapKey(EndGroupRuleDialogKeys.confirm);

    expect(beforeConfirm, isEmpty);
    expect(answers, [const CairoDay(year: 2026, month: 12, day: 15)]);
  });

  testWidgets('a second tap on confirm closes the dialog alone', (
    tester,
  ) async {
    await openDialog(tester);
    await tester.tapKey(EndGroupRuleDialogKeys.today);

    await activateTwice(
      tester,
      pressOf(tester, EndGroupRuleDialogKeys.confirm),
    );

    expect(find.byKey(open), findsOneWidget);
    expect(answers, [today]);
  });

  testWidgets('a second tap on «إلغاء» closes the dialog alone', (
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

  testWidgets('«إلغاء» after a day is picked ends nothing', (tester) async {
    await openDialog(tester);
    await tester.tapKey(EndGroupRuleDialogKeys.today);

    await tester.tapKey(EndGroupRuleDialogKeys.cancel);

    expect(answers, [null]);
    expect(find.byKey(EndGroupRuleDialogKeys.confirm), findsNothing);
  });

  testWidgets('a second tap on today asks once and ends nothing yet', (
    tester,
  ) async {
    await openDialog(tester);

    await activateTwice(
      tester,
      tapOf(tester, EndGroupRuleDialogKeys.today),
    );

    expect(find.byKey(EndGroupRuleDialogKeys.confirm), findsOneWidget);
    expect(answers, isEmpty);
  });

  testWidgets('a second tap on another day opens one calendar', (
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

  testWidgets('both steps scroll on a narrow phone with large text', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 480)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openDialog(tester);
    await tester.tapKey(EndGroupRuleDialogKeys.today);

    await tester.tapKey(EndGroupRuleDialogKeys.confirm);

    expect(tester.takeException(), isNull);
    expect(answers, [today]);
  });
}
