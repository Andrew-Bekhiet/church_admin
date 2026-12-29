import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const prayers = [
    'prayer_prime',
    'prayer_terce',
    'prayer_sext',
    'prayer_none',
    'prayer_vespers',
  ];

  /// The first prayer is on three days and the others on one, so its days
  /// take more lines than theirs.
  Future<void> pumpPrayers(WidgetTester tester, {required double textScale}) {
    tester.view
      ..physicalSize = const Size(360, 2400)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final week = RuleWeek.of([
      for (int day = 0; day < 3; day++)
        RuleWeekday(
          weekday: day,
          items: [
            for (final key in day == 0 ? prayers : prayers.take(1))
              RuleItem(
                key: key,
                type: CoreItemType.check,
                target: 1,
                core: false,
              ),
          ],
        ),
    ]);

    return SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        padding: const EdgeInsetsDirectional.all(16),
        child: RuleSectionsView.readOnly(entries: week.entries),
      ),
    );
  }

  Rect tileOf(WidgetTester tester, String key) =>
      tester.getRect(find.byKey(RuleEntryTileKeys.tileFor(key)));

  group('RuleSectionsView at 360 dp', () {
    testWidgets('four prayers stand in a row', (tester) async {
      await pumpPrayers(tester, textScale: 1);

      expect(
        tileOf(tester, 'prayer_none').top,
        tileOf(tester, 'prayer_prime').top,
      );
      expect(
        tileOf(tester, 'prayer_vespers').top,
        greaterThan(tileOf(tester, 'prayer_prime').bottom),
      );
    });

    testWidgets('three counted items stand in a row', (tester) async {
      const keys = ['c_00000001', 'c_00000002', 'c_00000003', 'c_00000004'];
      tester.view
        ..physicalSize = const Size(360, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final week = RuleWeek.of([
        RuleWeekday(
          weekday: 0,
          items: [
            for (final key in keys)
              RuleItem(
                key: key,
                type: CoreItemType.count,
                target: 2,
                core: false,
                title: 'بند',
              ),
          ],
        ),
      ]);

      await SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          child: RuleSectionsView.readOnly(entries: week.entries),
        ),
      );

      final first = tileOf(tester, keys.first);
      expect(
        [for (final key in keys.take(3)) tileOf(tester, key).top],
        everyElement(first.top),
      );
      expect(tileOf(tester, keys.last).top, greaterThan(first.bottom));
    });

    testWidgets('tiles of a row are of one height', (tester) async {
      await pumpPrayers(tester, textScale: 1);

      expect(
        tileOf(tester, 'prayer_terce').height,
        tileOf(tester, 'prayer_prime').height,
      );
    });

    testWidgets('a tile alone in the last row keeps the width of the others', (
      tester,
    ) async {
      await pumpPrayers(tester, textScale: 1);

      expect(
        tileOf(tester, 'prayer_vespers').width,
        tileOf(tester, 'prayer_prime').width,
      );
    });

    testWidgets("a very long class name stops at the tag's last line", (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(360, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final week = RuleWeek.of(const [
        RuleWeekday(
          weekday: 0,
          items: [
            RuleItem(
              key: 'prayer_prime',
              type: CoreItemType.check,
              target: 1,
              core: false,
              source: ItemSource(
                kind: RuleSource.cohort,
                cohortName:
                    'رابعة بنين الشهيد العظيم مارجرجس والقديسة دميانة '
                    'والأنبا أنطونيوس والأنبا بولا',
              ),
            ),
          ],
        ),
      ]);

      await SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(16),
          child: RuleSectionsView.readOnly(entries: week.entries),
        ),
      );

      final label = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.descendant(
            of: find.byKey(RuleEntryTileKeys.tagFor('prayer_prime')),
            matching: find.byKey(SpiritualNotebookTagKeys.label),
          ),
          matching: find.byType(RichText),
        ),
      );
      expect(label.didExceedMaxLines, isTrue);
    });

    for (final (name, isReadOnly) in [
      ('that is read is written whole', true),
      ('of an editor stops at two lines, a save on its way or not', false),
    ]) {
      testWidgets('a long title on a tile $name', (tester) async {
        tester.view
          ..physicalSize = const Size(360, 2400)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final entries = RuleWeek.of(const [
          RuleWeekday(
            weekday: 0,
            items: [
              RuleItem(
                key: 'c_0000abcd',
                type: CoreItemType.check,
                target: 1,
                core: false,
                title: 'أزور جدتي وأساعدها في البيت وأقرالها من الأجبية',
              ),
            ],
          ),
        ]).entries;

        await SpiritualNotebookTestApp.pump(
          tester,
          SingleChildScrollView(
            padding: const EdgeInsetsDirectional.all(16),
            child: isReadOnly
                ? RuleSectionsView.readOnly(entries: entries)
                : RuleSectionsView(entries: entries, onTap: null),
          ),
        );

        final title = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.byKey(RuleEntryTileKeys.nameFor('c_0000abcd')),
            matching: find.byType(RichText),
          ),
        );
        expect(title.didExceedMaxLines, !isReadOnly);
      });
    }

    testWidgets('a tag that names the days of a class is written whole', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(360, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const prime = RuleItem(
        key: 'prayer_prime',
        type: CoreItemType.check,
        target: 1,
        core: false,
      );
      final week = RuleWeek.of([
        const RuleWeekday(weekday: 0, items: [prime]),
        RuleWeekday(
          weekday: 5,
          items: [
            prime.copyWith(
              source: const ItemSource(
                kind: RuleSource.cohort,
                cohortName: 'رابعة',
              ),
            ),
          ],
        ),
      ]);

      await SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          padding: const EdgeInsetsDirectional.all(16),
          child: RuleSectionsView.readOnly(entries: week.entries),
        ),
      );

      final label = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.descendant(
            of: find.byKey(RuleEntryTileKeys.tagFor(prime.key)),
            matching: find.byKey(SpiritualNotebookTagKeys.label),
          ),
          matching: find.byType(RichText),
        ),
      );
      expect(label.didExceedMaxLines, isFalse);
    });

    testWidgets('large text takes fewer tiles a row and overflows nothing', (
      tester,
    ) async {
      await pumpPrayers(tester, textScale: 2);

      expect(
        tileOf(tester, 'prayer_terce').top,
        tileOf(tester, 'prayer_prime').top,
      );
      expect(
        tileOf(tester, 'prayer_sext').top,
        greaterThan(tileOf(tester, 'prayer_prime').bottom),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
