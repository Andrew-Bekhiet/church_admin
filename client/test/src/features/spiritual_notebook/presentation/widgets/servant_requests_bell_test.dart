import 'package:church_admin/src/features/home/presentation/widgets/home_mode_chip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_bell.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantRequestsBell', () {
    testWidgets('hides the badge and announces «الطلبات» when count is zero', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantRequestsBell(count: 0, onPressed: () {}),
      );

      expect(find.byKey(ServantRequestsBellKeys.badge), findsNothing);
      final semantics = tester.getSemantics(
        find.byKey(ServantRequestsBellKeys.self),
      );
      expect(semantics.label, 'الطلبات');
      expect(semantics, isSemantics(isButton: true, hasTapAction: true));
      handle.dispose();
    });

    testWidgets(
      'shows Arabic digits in the badge and announces the count up to 9',
      (tester) async {
        final handle = tester.ensureSemantics();

        await SpiritualNotebookTestApp.pump(
          tester,
          ServantRequestsBell(count: 9, onPressed: () {}),
        );

        final badge = tester.widget<Text>(
          find.byKey(ServantRequestsBellKeys.badge),
        );
        expect(badge.data, '٩');
        final semantics = tester.getSemantics(
          find.byKey(ServantRequestsBellKeys.self),
        );
        expect(semantics.label, 'الطلبات، ٩ جديدة');
        handle.dispose();
      },
    );

    testWidgets(
      'caps the badge at «٩+» above 9 while announcing the real count',
      (tester) async {
        final handle = tester.ensureSemantics();

        await SpiritualNotebookTestApp.pump(
          tester,
          ServantRequestsBell(count: 12, onPressed: () {}),
        );

        final badge = tester.widget<Text>(
          find.byKey(ServantRequestsBellKeys.badge),
        );
        expect(badge.data, '٩+');
        final semantics = tester.getSemantics(
          find.byKey(ServantRequestsBellKeys.self),
        );
        expect(semantics.label, 'الطلبات، ١٢ جديدة');
        handle.dispose();
      },
    );

    testWidgets('sits on the backdrop of the home mode chip beside it, in its '
        'colours', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        Row(
          children: [
            HomeModeChip(mode: HomeMode.sundaySchool, onPressed: () {}),
            ServantRequestsBell(count: 0, onPressed: () {}),
          ],
        ),
      );

      final chipFinder = find.descendant(
        of: find.byType(HomeModeChip),
        matching: find.byType(ActionChip),
      );
      final chip = tester.widget<ActionChip>(chipFinder);
      final chipIcon = tester.widget<Icon>(
        find.descendant(of: chipFinder, matching: find.byType(Icon)).first,
      );
      final bellStyle = tester
          .widget<IconButton>(find.byKey(ServantRequestsBellKeys.self))
          .style;

      expect(
        bellStyle?.backgroundColor?.resolve(const {}),
        chip.color?.resolve(const {}),
      );
      expect(bellStyle?.foregroundColor?.resolve(const {}), chipIcon.color);
    });

    testWidgets('fires onPressed on tap and meets minimum touch target size', (
      tester,
    ) async {
      bool pressed = false;

      await SpiritualNotebookTestApp.pump(
        tester,
        Center(
          child: ServantRequestsBell(
            count: 3,
            onPressed: () => pressed = true,
          ),
        ),
      );

      final buttonFinder = find.byKey(ServantRequestsBellKeys.self);
      final size = tester.getSize(buttonFinder);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));

      await tester.tap(buttonFinder);
      await tester.pump();
      expect(pressed, isTrue);
    });
  });
}
