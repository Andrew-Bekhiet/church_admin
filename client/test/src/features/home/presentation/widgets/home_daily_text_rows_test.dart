import 'package:church_admin/src/features/home/domain/models/home_daily_data.dart';
import 'package:church_admin/src/features/home/domain/models/home_daily_data_type.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_daily_text_rows.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_section_header.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/home_widget_pump.dart';

void main() {
  final longText = List.filled(40, 'كلمة طويلة جدا').join(' ');
  final data = HomeDailyData(
    verse: '$longText\n(١ تس ٥: ١٧)',
    sneksar: '٢٨ هاتور\n\n1-استشهاد القديس صرابامون\n2- نياحة القديس أكاكيوس',
    saying: 'قول قصير\n(القديس أنطونيوس)',
  );
  final tapped = <HomeDailyDataType>[];

  setUp(tapped.clear);

  Future<void> pumpRows(WidgetTester tester) => HomeWidgetPump.pump(
    tester,
    HomeDailyTextRows(dailyData: data, onTap: tapped.add),
  );

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data ?? '';

  testWidgets('shows one row per daily item', (tester) async {
    await pumpRows(tester);

    for (final type in HomeDailyDataType.values) {
      expect(find.byKey(HomeDailyTextRowsKeys.rowFor(type)), findsOneWidget);
      expect(textOf(tester, HomeDailyTextRowsKeys.titleFor(type)), type.title);
    }
  });

  testWidgets('shows the section header', (tester) async {
    await pumpRows(tester);

    final header = tester.widget<HomeSectionHeader>(
      find.byKey(HomeDailyTextRowsKeys.header),
    );
    expect(header.title, 'اليوم');
  });

  testWidgets('each row previews its text on one line', (tester) async {
    await pumpRows(tester);

    for (final type in HomeDailyDataType.values) {
      final preview = tester.widget<Text>(
        find.byKey(HomeDailyTextRowsKeys.previewFor(type)),
      );

      expect(preview.data, data.previewOf(type));
      expect(preview.maxLines, 1);
    }
  });

  testWidgets('tapping a row reports its item', (tester) async {
    await pumpRows(tester);

    for (final type in HomeDailyDataType.values) {
      await tester.tap(find.byKey(HomeDailyTextRowsKeys.rowFor(type)));
    }

    expect(tapped, HomeDailyDataType.values);
  });

  testWidgets('shows a loading indicator, and no rows, until the texts load', (
    tester,
  ) async {
    await HomeWidgetPump.pump(
      tester,
      HomeDailyTextRows(dailyData: null, onTap: tapped.add),
    );

    expect(find.byKey(HomeDailyTextRowsKeys.loading), findsOneWidget);
    expect(
      find.byKey(HomeDailyTextRowsKeys.rowFor(HomeDailyDataType.verse)),
      findsNothing,
    );
  });

  testWidgets('long previews ellipsize without overflow at 360 px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpRows(tester);

    expect(tester.takeException(), isNull);
    final preview = tester.widget<Text>(
      find.byKey(HomeDailyTextRowsKeys.previewFor(HomeDailyDataType.verse)),
    );
    expect(preview.overflow, TextOverflow.ellipsis);
  });
}
