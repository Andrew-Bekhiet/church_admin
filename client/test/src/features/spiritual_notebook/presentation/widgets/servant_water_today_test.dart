import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_water_drop.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_water_today.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantWaterToday', () {
    const sampleDrops = [
      ServantWaterDrop(label: 'باكر', done: true),
      ServantWaterDrop(label: 'الكتاب', done: false, sublabel: '١/٢'),
      ServantWaterDrop(label: 'النوم', done: false),
    ];

    testWidgets('shows title, Arabic count, labels, and optional sublabel', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const Padding(
          padding: EdgeInsetsDirectional.all(16),
          child: ServantWaterToday(drops: sampleDrops),
        ),
      );

      expect(
        tester.widget<Text>(find.byKey(ServantWaterTodayKeys.title)).data,
        'مية النهارده',
      );
      expect(
        tester.widget<Text>(find.byKey(ServantWaterTodayKeys.count)).data,
        '١/٣',
      );
      expect(
        tester
            .widget<Text>(find.byKey(ServantWaterTodayKeys.dropLabelFor(0)))
            .data,
        'باكر',
      );
      expect(
        tester
            .widget<Text>(find.byKey(ServantWaterTodayKeys.dropLabelFor(1)))
            .data,
        'الكتاب',
      );
      expect(
        tester
            .widget<Text>(find.byKey(ServantWaterTodayKeys.dropSublabelFor(1)))
            .data,
        '١/٢',
      );
      expect(
        find.byKey(ServantWaterTodayKeys.dropSublabelFor(0)),
        findsNothing,
      );
      expect(
        tester
            .widget<Text>(find.byKey(ServantWaterTodayKeys.dropLabelFor(2)))
            .data,
        'النوم',
      );
    });

    testWidgets('shows ٠/٣ when none are done and ٣/٣ when all are done', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantWaterToday(
          drops: [
            ServantWaterDrop(label: 'باكر', done: false),
            ServantWaterDrop(label: 'الكتاب', done: false),
            ServantWaterDrop(label: 'النوم', done: false),
          ],
        ),
      );

      expect(
        tester.widget<Text>(find.byKey(ServantWaterTodayKeys.count)).data,
        '٠/٣',
      );

      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantWaterToday(
          drops: [
            ServantWaterDrop(label: 'باكر', done: true),
            ServantWaterDrop(label: 'الكتاب', done: true),
            ServantWaterDrop(label: 'النوم', done: true),
          ],
        ),
      );

      expect(
        tester.widget<Text>(find.byKey(ServantWaterTodayKeys.count)).data,
        '٣/٣',
      );
    });

    testWidgets('fills completed drops and outlines incomplete drops', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantWaterToday(drops: sampleDrops),
      );

      final doneSurface = tester.widget<Material>(
        find.byKey(ServantWaterTodayKeys.dropSurfaceFor(0)),
      );
      final undoneSurface = tester.widget<Material>(
        find.byKey(ServantWaterTodayKeys.dropSurfaceFor(2)),
      );
      final doneIcon = tester.widget<Icon>(
        find.byKey(ServantWaterTodayKeys.dropIconFor(0)),
      );
      final undoneIcon = tester.widget<Icon>(
        find.byKey(ServantWaterTodayKeys.dropIconFor(2)),
      );
      final context = tester.element(
        find.byKey(ServantWaterTodayKeys.dropSurfaceFor(0)),
      );
      final colorScheme = ColorScheme.of(context);
      final notebookColors = SpiritualNotebookColors.of(context);

      expect(doneSurface.color, notebookColors.waterContainer);
      expect(
        doneSurface.shape,
        isA<RoundedRectangleBorder>().having(
          (shape) => shape.side,
          'side',
          BorderSide.none,
        ),
      );
      expect(undoneSurface.color, colorScheme.surfaceContainerLowest);
      expect(
        undoneSurface.shape,
        isA<RoundedRectangleBorder>().having(
          (shape) => shape.side,
          'side',
          BorderSide(color: colorScheme.outlineVariant),
        ),
      );
      expect(doneIcon.fill, 1);
      expect(doneIcon.color, notebookColors.water);
      expect(undoneIcon.fill, 0);
      expect(undoneIcon.color, colorScheme.onSurfaceVariant);
    });

    testWidgets('a day with fewer drops counts only those', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantWaterToday(
          drops: [ServantWaterDrop(label: 'باكر', done: true)],
        ),
      );

      expect(
        tester.widget<Text>(find.byKey(ServantWaterTodayKeys.count)).data,
        '١/١',
      );
    });

    testWidgets('tapping a drop calls onTap with its index', (tester) async {
      final tappedIndices = <int>[];

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantWaterToday(drops: sampleDrops, onTap: tappedIndices.add),
      );

      await tester.tap(find.byKey(ServantWaterTodayKeys.dropFor(1)));
      await tester.tap(find.byKey(ServantWaterTodayKeys.dropFor(2)));
      await tester.pump();

      expect(tappedIndices, [1, 2]);
    });

    testWidgets('read-only mode renders drops without button semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantWaterToday(drops: sampleDrops),
      );

      final size = tester.getSize(find.byKey(ServantWaterTodayKeys.dropFor(0)));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));

      final semantics = tester.getSemantics(
        find.byKey(ServantWaterTodayKeys.dropFor(1)),
      );
      expect(semantics.label, contains('الكتاب ١/٢'));
      expect(semantics, isNot(isSemantics(isButton: true)));

      handle.dispose();
    });
  });
}
