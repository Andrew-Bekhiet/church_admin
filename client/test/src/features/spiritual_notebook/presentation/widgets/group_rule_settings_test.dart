import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft_problem.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 10);

  NewGroupRuleDraft draft() => NewGroupRuleDraft.forCohort(
    const CoreCohort(
      id: 'service-1',
      ref: 'svc:service-1',
      name: 'ابتدائي',
      kind: CoreCohortKind.service,
      deleted: false,
      canSetServantsRule: true,
    ),
    today: today,
    programItems: const [],
  ).copyWith(endsOn: () => today.plusDays(27));

  Widget card() => GroupRuleSettingsCard(
    title: 'قانون خدمة ابتدائي',
    draft: draft(),
    onChange: () {},
    error: GroupRuleDraftProblem.endsBeforeStart.message,
  );

  Widget sheet() => GroupRuleSettingsSheet(
    draft: draft(),
    onModeChosen: (_) {},
    onAudienceToggled: (_) {},
    onStartChosen: (_) {},
    onEndChosen: (_) {},
    error: GroupRuleDraftProblem.endsBeforeStart.message,
  );

  /// The nearest surface that is painted: a text button's own is clear.
  Color surfaceUnder(WidgetTester tester, Finder finder) => tester
      .widgetList<Material>(
        find.ancestor(of: finder, matching: find.byType(Material)),
      )
      .map((material) => material.color)
      .nonNulls
      .firstWhere((color) => color.a == 1);

  double contrastOf(WidgetTester tester, Finder finder) =>
      NotebookContrast.textColorOf(tester, finder).contrastAgainst(
        surfaceUnder(tester, finder),
      );

  setUpAll(() => initializeDateFormatting('ar_EG'));

  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';

    testWidgets('the card reads in $theme', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        card(),
        theme: NotebookContrast.appTheme(dark: dark),
      );

      for (final line in [
        find.byKey(GroupRuleSettingsCardKeys.title),
        find.byKey(GroupRuleSettingsCardKeys.kind),
        find.byKey(GroupRuleSettingsCardKeys.dates),
        find.byKey(GroupRuleSettingsCardKeys.error),
        find.descendant(
          of: find.byKey(GroupRuleSettingsCardKeys.change),
          matching: find.byType(Text),
        ),
      ]) {
        expect(
          contrastOf(tester, line),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          reason: '$line',
        );
      }
    });

    testWidgets("the sheet's error and «تمام» read in $theme", (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        BottomSheet(
          onClosing: () {},
          enableDrag: false,
          builder: (_) => sheet(),
        ),
        theme: NotebookContrast.appTheme(dark: dark),
      );
      await tester.pumpAndSettle();

      for (final line in [
        find.byKey(GroupRuleSettingsSheetKeys.error),
        find.descendant(
          of: find.byKey(GroupRuleSettingsSheetKeys.done),
          matching: find.byType(Text),
        ),
      ]) {
        expect(
          contrastOf(tester, line),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          reason: '$line',
        );
      }
    });
  }

  for (final width in [320.0, 360.0]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('the card and the sheet fit $width wide at text $scale', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 700);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await SpiritualNotebookTestApp.pump(
          tester,
          SingleChildScrollView(child: Column(children: [card(), sheet()])),
          theme: NotebookContrast.appTheme(dark: false),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        for (final key in [
          GroupRuleSettingsCardKeys.change,
          GroupRuleSettingsSheetKeys.endOpen,
          GroupRuleSettingsSheetKeys.done,
        ]) {
          expect(
            tester.getSize(find.byKey(key)).height,
            greaterThanOrEqualTo(kMinInteractiveDimension),
          );
        }
      });
    }
  }

  testWidgets('the last control of the sheet ends above the navigation bar', (
    tester,
  ) async {
    const navigationBar = 48.0;
    const phone = Size(360, 500);
    tester.view
      ..physicalSize = phone
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(bottom: navigationBar);
    addTearDown(tester.view.reset);
    await SpiritualNotebookTestApp.pump(tester, sheet());

    await tester.ensureVisible(find.byKey(GroupRuleSettingsSheetKeys.done));
    await tester.pumpAndSettle();

    expect(
      tester.getRect(find.byKey(GroupRuleSettingsSheetKeys.done)).bottom,
      lessThanOrEqualTo(phone.height - navigationBar),
    );
  });
}
