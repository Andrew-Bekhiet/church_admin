import 'package:church_admin/src/features/home/domain/models/home_daily_data_type.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_birthdays_card.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_birthdays_section.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_daily_text_rows.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_daily_text_sheet.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_mode_card.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_mode_cards.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_my_class_card.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_notebook_today_card.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shown_texts.dart';
import '../../../../utils.dart';
import '../../support/fake_home_daily_data_repository.dart';
import '../../support/home_core_fixture.dart';
import '../../support/home_screen_harness.dart';

void main() {
  late HomeScreenHarness harness;

  setUp(() => harness = HomeScreenHarness());

  tearDown(defaultTearDown);

  testWidgets('shows the modes, «نوتتي النهارده», the birthdays, «فصلي» and '
      '«اليوم», top to bottom', (tester) async {
    harness
      ..reduceMotion = true
      ..signInAs(HomeCoreFixture.servant)
      ..dailyData = FakeHomeDailyDataRepository(birthdays: ['ann'])
      ..core.profile = HomeCoreFixture.notebookProfile
      ..core.cohorts = const [HomeCoreFixture.myClass];
    await harness.pump(tester);

    final tops = [
      HomeModeCardsKeys.modeKeyFor(HomeMode.sundaySchool),
      HomeNotebookTodayCardKeys.self,
      HomeBirthdaysSectionKeys.birthdaysButtonKey,
      HomeMyClassCardKeys.self,
      HomeDailyTextRowsKeys.self,
    ].map((key) => tester.getTopLeft(find.byKey(key)).dy).toList();

    expect(tops, tops.sorted((a, b) => a.compareTo(b)));

    await harness.unmount(tester);
  });

  group('birthdays', () {
    testWidgets('are listed on the summary', (tester) async {
      harness.dailyData = FakeHomeDailyDataRepository(
        birthdays: ['ann', 'ben'],
      );
      await harness.pump(tester);

      final [first, second] = harness.dailyData.birthdays;
      expect(
        tester.textIn(find.byKey(HomeBirthdaysCardKeys.preview)),
        '$first، $second',
      );

      await harness.unmount(tester);
    });

    testWidgets('are hidden when nobody has a birthday today', (tester) async {
      await harness.pump(tester);

      expect(
        find.byKey(HomeBirthdaysSectionKeys.birthdaysButtonKey),
        findsNothing,
      );

      await harness.unmount(tester);
    });

    testWidgets('tapping them opens advanced search with the birthdays query', (
      tester,
    ) async {
      harness.dailyData = FakeHomeDailyDataRepository(birthdays: ['ann']);
      await harness.pump(tester);

      await harness.openSummarySection(
        tester,
        HomeBirthdaysSectionKeys.birthdaysButtonKey,
      );

      expect(harness.advancedSearchExtras, [harness.dailyData.birthdaysQuery]);

      await harness.unmount(tester);
    });
  });

  group('daily texts', () {
    testWidgets('each row shows its title and a line of its text', (
      tester,
    ) async {
      harness.dailyData = FakeHomeDailyDataRepository(
        verse: 'a verse\n(a book 1: 2)',
        sneksar: 'a coptic date\n\n1-first commemoration\n2-second one',
        saying: 'a saying\n(a father)',
      );
      await harness.pump(tester);

      const previews = {
        HomeDailyDataType.verse: 'a verse (a book 1: 2)',
        HomeDailyDataType.sneksar:
            'a coptic date: first commemoration، second one',
        HomeDailyDataType.saying: 'a saying (a father)',
      };
      for (final type in HomeDailyDataType.values) {
        await tester.ensureVisible(
          find.byKey(HomeDailyTextRowsKeys.rowFor(type)),
        );

        expect(
          tester
              .widget<Text>(find.byKey(HomeDailyTextRowsKeys.titleFor(type)))
              .data,
          type.title,
        );
        expect(
          tester
              .widget<Text>(find.byKey(HomeDailyTextRowsKeys.previewFor(type)))
              .data,
          previews[type],
        );
      }

      await harness.unmount(tester);
    });

    testWidgets('tapping a row opens its sheet', (tester) async {
      await harness.pump(tester);

      await harness.openSummarySection(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.sneksar),
      );

      expect(find.byKey(HomeDailyTextSheetKeys.shareButtonKey), findsOneWidget);

      await harness.unmount(tester);
    });
  });

  group('mode cards', () {
    testWidgets('both modes are offered with their names', (tester) async {
      await harness.pump(tester);

      for (final (mode, name) in [
        (HomeMode.sundaySchool, 'مدارس الأحد'),
        (HomeMode.churchData, 'الافتقاد'),
      ]) {
        final card = find.byKey(HomeModeCardsKeys.modeKeyFor(mode));

        expect(
          tester.textIn(
            find.descendant(
              of: card,
              matching: find.byKey(HomeModeCardKeys.label),
            ),
          ),
          name,
        );
      }

      await harness.unmount(tester);
    });

    testWidgets('only the current mode is marked selected', (tester) async {
      harness.preferences.lastHomeMode = HomeMode.churchData;
      await harness.pump(tester);

      final checkedModes = HomeMode.values.where(
        (mode) => find
            .descendant(
              of: find.byKey(HomeModeCardsKeys.modeKeyFor(mode)),
              matching: find.byKey(HomeModeCardKeys.selectedCheck),
            )
            .evaluate()
            .isNotEmpty,
      );

      expect(checkedModes, [HomeMode.churchData]);

      await harness.unmount(tester);
    });
  });
}
