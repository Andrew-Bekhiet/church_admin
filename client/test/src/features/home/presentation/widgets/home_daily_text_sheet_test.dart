import 'package:church_admin/src/features/home/domain/models/home_daily_data_type.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_daily_sneksar_body.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_daily_text_rows.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_daily_text_sheet.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shown_texts.dart';
import '../../../../utils.dart';
import '../../../spiritual_notebook/support/latin_digits.dart';
import '../../support/fake_home_daily_data_repository.dart';
import '../../support/home_screen_harness.dart';

void main() {
  const smallScreen = Size(320, 480);

  late HomeScreenHarness harness;

  setUp(() => harness = HomeScreenHarness());

  tearDown(defaultTearDown);

  group('verse', () {
    testWidgets('shows the verse', (tester) async {
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.verse),
      );

      expect(
        tester.textIn(find.byKey(HomeDailyTextSheetKeys.text)),
        harness.dailyData.verse,
      );

      await harness.unmount(tester);
    });

    testWidgets('shows the verse title', (tester) async {
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.verse),
      );

      expect(
        tester.textIn(find.byKey(HomeDailyTextSheetKeys.title)),
        HomeDailyDataType.verse.title,
      );

      await harness.unmount(tester);
    });

    testWidgets('offers sharing and another verse', (tester) async {
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.verse),
      );

      expect(find.byKey(HomeDailyTextSheetKeys.shareButtonKey), findsOneWidget);
      expect(
        find.byKey(HomeDailyTextSheetKeys.newItemButtonKey),
        findsOneWidget,
      );

      await harness.unmount(tester);
    });

    testWidgets('asking for another verse shows the new verse', (
      tester,
    ) async {
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.verse),
      );

      await tester.tap(find.byKey(HomeDailyTextSheetKeys.newItemButtonKey));
      await tester.pumpAndSettle();

      expect(
        tester.textIn(find.byKey(HomeDailyTextSheetKeys.text)),
        harness.dailyData.refreshedVerse,
      );

      await harness.unmount(tester);
    });

    testWidgets('sharing hands the shown verse to the share sheet', (
      tester,
    ) async {
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.verse),
      );

      await tester.tap(find.byKey(HomeDailyTextSheetKeys.shareButtonKey));

      expect(harness.share.sharedTexts, [harness.dailyData.verse]);

      await harness.unmount(tester);
    });

    testWidgets('sharing after asking for another verse shares the new one', (
      tester,
    ) async {
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.verse),
      );
      await tester.tap(find.byKey(HomeDailyTextSheetKeys.newItemButtonKey));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(HomeDailyTextSheetKeys.shareButtonKey));

      expect(harness.share.sharedTexts, [harness.dailyData.refreshedVerse]);

      await harness.unmount(tester);
    });
  });

  group('saying', () {
    testWidgets('asking for another saying shows the new saying', (
      tester,
    ) async {
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.saying),
      );

      await tester.tap(find.byKey(HomeDailyTextSheetKeys.newItemButtonKey));
      await tester.pumpAndSettle();

      expect(
        tester.textIn(find.byKey(HomeDailyTextSheetKeys.text)),
        harness.dailyData.refreshedSaying,
      );

      await harness.unmount(tester);
    });
  });

  group('sneksar', () {
    testWidgets('shows the sneksar', (tester) async {
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.sneksar),
      );

      expect(
        tester.textIn(
          find.byKey(HomeDailySneksarBodyKeys.commemorationFor(0)),
        ),
        harness.dailyData.sneksar,
      );

      await harness.unmount(tester);
    });

    testWidgets('numbers each commemoration in Arabic digits, with no Latin '
        'digit left', (tester) async {
      harness.dailyData = FakeHomeDailyDataRepository(
        sneksar: '15 هاتور\n\n1- نياحة الأنبا مرقس\n\n2- استشهاد مار مينا',
      );
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.sneksar),
      );

      for (final (index, number) in ['١', '٢'].indexed) {
        expect(
          tester
              .widget<Text>(
                find.byKey(HomeDailySneksarBodyKeys.numberFor(index)),
              )
              .data,
          number,
        );
      }
      expect(
        LatinDigits.textsUnder(tester, find.byType(HomeDailyTextSheet)),
        isEmpty,
      );

      await harness.unmount(tester);
    });

    testWidgets('writes every digit of the date and of a commemoration in '
        'Arabic digits, keeping a leading zero', (tester) async {
      harness.dailyData = FakeHomeDailyDataRepository(
        sneksar: '05 هاتور 1743\n\n1- نياحة الأنبا مرقس سنة 303',
      );
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.sneksar),
      );

      expect(
        tester.widget<Text>(find.byKey(HomeDailySneksarBodyKeys.date)).data,
        '٠٥ هاتور ١٧٤٣',
      );
      expect(
        tester.textIn(
          find.byKey(HomeDailySneksarBodyKeys.commemorationFor(0)),
        ),
        'نياحة الأنبا مرقس سنة ٣٠٣',
      );

      await harness.unmount(tester);
    });

    testWidgets('has no button for another sneksar', (tester) async {
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.sneksar),
      );

      expect(
        find.byKey(HomeDailyTextSheetKeys.newItemButtonKey),
        findsNothing,
      );

      await harness.unmount(tester);
    });
  });

  group('a very long text on a small screen', () {
    testWidgets('does not overflow and keeps the sharing button reachable', (
      tester,
    ) async {
      final longVerse = List.filled(60, 'verse').join(' ');
      harness.dailyData = FakeHomeDailyDataRepository(verse: longVerse);
      await harness.pump(tester);
      tester.view.physicalSize = smallScreen;
      await harness.openSummarySection(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.verse),
      );

      await tester.ensureVisible(
        find.byKey(HomeDailyTextSheetKeys.shareButtonKey),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byKey(HomeDailyTextSheetKeys.shareButtonKey), findsOneWidget);

      await harness.unmount(tester);
    });
  });

  group('dismissing', () {
    testWidgets('tapping the scrim closes the sheet', (tester) async {
      await harness.openSheet(
        tester,
        HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.verse),
      );

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.byType(HomeDailyTextSheet), findsNothing);

      await harness.unmount(tester);
    });
  });
}
