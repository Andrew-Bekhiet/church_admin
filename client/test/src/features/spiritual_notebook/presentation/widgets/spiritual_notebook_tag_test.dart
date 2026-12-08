import 'package:church_admin/church_admin.dart';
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
  });
}
