import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_rule_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const setByPriest = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    setByName: 'أبونا أنطونيوس',
    effectiveDate: '2026-11-21',
    weekdays: [],
    offeredItems: [],
  );

  Future<void> pump(
    WidgetTester tester,
    RuleView rule, {
    required bool ownRule,
    String displayName = 'مينا فوزي',
  }) => SpiritualNotebookTestApp.pump(
    tester,
    ServantRuleHeader(
      displayName: displayName,
      rule: rule,
      ownRule: ownRule,
    ),
  );

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  setUpAll(() => initializeDateFormatting('ar_EG'));

  group('ServantRuleHeader', () {
    testWidgets('«قانوني» is headed by who set it', (tester) async {
      await pump(tester, setByPriest, ownRule: true);

      expect(
        textOf(tester, ServantRuleHeaderKeys.heading),
        'قانونك من أبونا أنطونيوس',
      );
    });

    testWidgets('a rule headed by who set it does not name him again', (
      tester,
    ) async {
      await pump(tester, setByPriest, ownRule: true);

      expect(
        textOf(tester, ServantRuleHeaderKeys.setBy),
        'من يوم: ${'2026-11-21'.leftToRightDate}',
      );
    });

    testWidgets('a rule headed by who set it, with no day it applies from, '
        'has no line under it', (tester) async {
      await pump(
        tester,
        const RuleView(
          source: RuleSource.personal,
          setByKind: 'account',
          setByName: 'أبونا أنطونيوس',
          weekdays: [],
          offeredItems: [],
        ),
        ownRule: true,
      );

      expect(find.byKey(ServantRuleHeaderKeys.setBy), findsNothing);
    });

    testWidgets("a member's rule is headed by his name", (tester) async {
      await pump(tester, setByPriest, ownRule: false);

      expect(textOf(tester, ServantRuleHeaderKeys.heading), 'مينا فوزي');
    });

    testWidgets("a member's rule still says who set it", (tester) async {
      await pump(tester, setByPriest, ownRule: false);

      expect(
        textOf(tester, ServantRuleHeaderKeys.setBy),
        'حطّه أبونا أنطونيوس · من يوم: ${'2026-11-21'.leftToRightDate}',
      );
    });

    testWidgets('a rule that names no one is headed by who set the rule it '
        'comes from', (tester) async {
      await pump(
        tester,
        const RuleView(
          source: RuleSource.program,
          setByKind: 'program',
          fullRuleSource: ItemSource(
            kind: RuleSource.cohort,
            cohortName: 'رابعة',
            setByName: 'بيشوي سمير',
          ),
          weekdays: [],
          offeredItems: [],
        ),
        ownRule: true,
      );

      expect(
        textOf(tester, ServantRuleHeaderKeys.heading),
        'قانونك من بيشوي سمير',
      );
    });

    for (final (name, setter, line) in [
      ('is credited to who set it', 'بيشوي سمير', 'حطّه بيشوي سمير'),
      ('that names no one is not credited to the program', null, null),
    ]) {
      testWidgets("a member's class rule $name", (tester) async {
        await pump(
          tester,
          RuleView(
            source: RuleSource.program,
            setByKind: 'program',
            fullRuleSource: ItemSource(
              kind: RuleSource.cohort,
              cohortName: 'رابعة',
              setByName: setter,
            ),
            weekdays: const [],
            offeredItems: const [],
          ),
          ownRule: false,
        );

        final setBy = find.byKey(ServantRuleHeaderKeys.setBy);
        expect(
          [for (final text in tester.widgetList<Text>(setBy)) text.data],
          [?line],
        );
      });
    }

    testWidgets('a setter with a blank name is not named', (tester) async {
      await pump(
        tester,
        const RuleView(
          source: RuleSource.personal,
          setByKind: 'account',
          setByName: ' ',
          weekdays: [],
          offeredItems: [],
        ),
        ownRule: true,
      );

      expect(textOf(tester, ServantRuleHeaderKeys.heading), 'مينا فوزي');
      expect(textOf(tester, ServantRuleHeaderKeys.setBy), 'شخصي');
    });

    testWidgets('with nothing to say of who set it and since when, there is '
        'no line for it', (tester) async {
      await pump(
        tester,
        const RuleView(
          source: RuleSource.personal,
          setByKind: 'account',
          weekdays: [],
          offeredItems: [],
        ),
        ownRule: false,
      );

      expect(find.byKey(ServantRuleHeaderKeys.setBy), findsNothing);
    });

    testWidgets('the circle has the first letter of who set «قانوني»', (
      tester,
    ) async {
      await pump(tester, setByPriest, ownRule: true);

      expect(textOf(tester, ServantRuleHeaderKeys.letter), 'أ');
    });

    testWidgets("the circle of a member's rule has his first letter", (
      tester,
    ) async {
      await pump(tester, setByPriest, ownRule: false);

      expect(textOf(tester, ServantRuleHeaderKeys.letter), 'م');
    });

    testWidgets('the circle of a member with no name is not empty', (
      tester,
    ) async {
      await pump(tester, setByPriest, ownRule: false, displayName: '');

      expect(textOf(tester, ServantRuleHeaderKeys.letter), '؟');
    });

    for (final dark in [false, true]) {
      testWidgets(
        'every line of the header reads on what it is drawn on '
        '(${dark ? 'dark' : 'light'})',
        (tester) async {
          await SpiritualNotebookTestApp.pump(
            tester,
            const ServantRuleHeader(
              displayName: 'مينا فوزي',
              rule: RuleView(
                source: RuleSource.program,
                setByKind: 'program',
                weekdays: [],
                offeredItems: [],
                upcoming: RuleView(
                  source: RuleSource.personal,
                  setByKind: 'account',
                  effectiveDate: '2026-12-14',
                  weekdays: [],
                  offeredItems: [],
                ),
              ),
              ownRule: true,
            ),
            theme: NotebookContrast.appTheme(dark: dark),
          );

          final letter = find.byKey(ServantRuleHeaderKeys.letter);
          final circle = tester.widget<CircleAvatar>(
            find.byKey(ServantRuleHeaderKeys.avatar),
          );
          expect(
            NotebookContrast.textColorOf(tester, letter).contrastAgainst(
              circle.backgroundColor ?? Colors.transparent,
            ),
            greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          );
          for (final line in [
            ServantRuleHeaderKeys.heading,
            ServantRuleHeaderKeys.setBy,
            ServantRuleHeaderKeys.upcomingStart,
          ]) {
            final text = find.byKey(line);
            expect(
              NotebookContrast.textColorOf(
                tester,
                text,
              ).contrastAgainst(NotebookContrast.surfaceUnder(tester, text)),
              greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
              reason: '$line',
            );
          }
          final box = tester.widget<DecoratedBox>(
            find.descendant(
              of: find.byKey(ServantRuleHeaderKeys.sourceTag),
              matching: find.byKey(SpiritualNotebookTagKeys.self),
            ),
          );
          final label = find.descendant(
            of: find.byKey(ServantRuleHeaderKeys.sourceTag),
            matching: find.byKey(SpiritualNotebookTagKeys.label),
          );
          expect(
            NotebookContrast.textColorOf(tester, label).contrastAgainst(
              (box.decoration as ShapeDecoration).color ?? Colors.transparent,
            ),
            greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          );
        },
      );
    }

    testWidgets('long names fit a narrow screen with large text', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(360, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pump(
        tester,
        const RuleView(
          source: RuleSource.program,
          setByKind: 'program',
          effectiveDate: '2026-11-21',
          fullRuleSource: ItemSource(
            kind: RuleSource.cohort,
            cohortName: 'القديس مارمرقس الرسول للمرحلة الإعدادية بنين',
            setByName: 'أبونا أنطونيوس عبد المسيح ميخائيل',
          ),
          weekdays: [],
          offeredItems: [],
        ),
        ownRule: true,
      );

      expect(tester.takeException(), isNull);
    });
  });
}
