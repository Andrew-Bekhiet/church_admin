import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('SpiritualNotebookTag', () {
    testWidgets('beta shows بيتا with primary container tone', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const Center(child: SpiritualNotebookTag.beta()),
      );

      final pill = tester.widget<DecoratedBox>(
        find.byKey(SpiritualNotebookTagKeys.self),
      );
      final label = tester.widget<Text>(
        find.byKey(SpiritualNotebookTagKeys.label),
      );
      final context = tester.element(find.byKey(SpiritualNotebookTagKeys.self));
      final colorScheme = ColorScheme.of(context);
      final decoration = pill.decoration as ShapeDecoration;
      final shape = decoration.shape as StadiumBorder;

      expect(label.data, 'بيتا');
      expect(decoration.color, colorScheme.primaryContainer);
      expect(label.style?.color, colorScheme.onPrimaryContainer);
      expect(shape.side, BorderSide.none);
    });

    testWidgets('comingSoon shows قريبا with neutral outlined tone', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const Center(child: SpiritualNotebookTag.comingSoon()),
      );

      final pill = tester.widget<DecoratedBox>(
        find.byKey(SpiritualNotebookTagKeys.self),
      );
      final label = tester.widget<Text>(
        find.byKey(SpiritualNotebookTagKeys.label),
      );
      final context = tester.element(find.byKey(SpiritualNotebookTagKeys.self));
      final notebookColors = SpiritualNotebookColors.of(context);
      final decoration = pill.decoration as ShapeDecoration;
      final shape = decoration.shape as StadiumBorder;

      expect(label.data, 'قريبا');
      expect(decoration.color, notebookColors.neutralContainer);
      expect(label.style?.color, notebookColors.onNeutralContainer);
      expect(shape.side.color, notebookColors.neutral);
    });
  });
}
