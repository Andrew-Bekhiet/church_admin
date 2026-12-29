import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_day_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_prayer_buttons.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_prayer_label.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_ring_counter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

/// The servant's notebook names what a class's or service's rule puts in his
/// day: a free item by its title, a reading by today's chapters, and who put
/// it there.
void main() {
  const priestSource = ItemSource(
    kind: RuleSource.cohort,
    cohortId: 'service-1',
    cohortName: 'ثانوي',
    ruleId: 'rule-1',
    setByName: 'أبونا',
  );
  const jesusPrayer = DayItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 50,
    value: 30,
    core: false,
  );
  const reading = DayItem(
    key: 'r_0000abcd',
    type: CoreItemType.count,
    target: 1,
    value: 0,
    core: false,
    reading: ReadingSpec(
      book: 'ACT',
      bookName: 'أعمال الرسل',
      fromChapter: 3,
      toChapter: 3,
    ),
    source: priestSource,
  );
  const visit = DayItem(
    key: 'c_0a1b2c3d',
    type: CoreItemType.check,
    target: 1,
    value: 0,
    core: false,
    title: 'زيارة مريض',
    source: priestSource,
  );

  Future<void> pumpDay(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: ServantNotebookDaySection(
          dayView: DayView(
            day: '2026-12-01',
            editable: true,
            complete: false,
            items: const [jesusPrayer, reading, visit],
            progress: ProgressSnapshot.fromJson(const {}),
          ),
          dayName: 'النهارده',
          onMarkItem: (_, _) {},
          onRecordCommunion: () {},
        ),
      ),
    );
  }

  String? textIn(WidgetTester tester, Key of, Key key) => tester
      .widget<Text>(
        find.descendant(of: find.byKey(of), matching: find.byKey(key)),
      )
      .data;

  group('ServantNotebookDaySection', () {
    testWidgets("a reading counts today's chapters by its book", (
      tester,
    ) async {
      await pumpDay(tester);

      expect(
        textIn(
          tester,
          ServantNotebookDaySectionKeys.counterFor(reading.key),
          ServantRingCounterKeys.label,
        ),
        reading.nameIn(t),
      );
    });

    testWidgets('a reading says who set it', (tester) async {
      await pumpDay(tester);

      expect(
        textIn(
          tester,
          ServantNotebookDaySectionKeys.counterFor(reading.key),
          ServantRingCounterKeys.note,
        ),
        priestSource.briefIn(t),
      );
    });

    testWidgets('a program counter names no one', (tester) async {
      await pumpDay(tester);

      expect(
        find.descendant(
          of: find.byKey(
            ServantNotebookDaySectionKeys.counterFor(jesusPrayer.key),
          ),
          matching: find.byKey(ServantRingCounterKeys.note),
        ),
        findsNothing,
      );
    });

    testWidgets('a free item done or not is called by its title', (
      tester,
    ) async {
      await pumpDay(tester);

      expect(
        textIn(
          tester,
          ServantPrayerButtonsKeys.buttonFor(visit.key),
          ServantPrayerLabelKeys.labelFor(visit.key),
        ),
        visit.title,
      );
    });

    testWidgets('a free item done or not says who set it', (tester) async {
      await pumpDay(tester);

      expect(
        textIn(
          tester,
          ServantPrayerButtonsKeys.buttonFor(visit.key),
          ServantPrayerLabelKeys.noteFor(visit.key),
        ),
        priestSource.briefIn(t),
      );
    });
  });
}
