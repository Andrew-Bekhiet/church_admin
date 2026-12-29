import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_coming_soon_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/spiritual_notebook_tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const title = 'فصلي';

  group('ServantComingSoonCard', () {
    testWidgets(
      'dims the child, shows the shared «قريبا» tag, and announces «<title>، قريبا»',
      (tester) async {
        final handle = tester.ensureSemantics();

        await SpiritualNotebookTestApp.pump(
          tester,
          const ServantComingSoonCard(
            title: title,
            child: SizedBox(width: 240, height: 120),
          ),
        );

        final opacity = tester.widget<Opacity>(
          find.byKey(ServantComingSoonCardKeys.dimmedContent),
        );
        expect(opacity.opacity, lessThan(1));

        final tagLabel = find.descendant(
          of: find.byKey(ServantComingSoonCardKeys.pill),
          matching: find.byKey(SpiritualNotebookTagKeys.label),
        );
        expect(tester.widget<Text>(tagLabel).data, 'قريبا');

        final semantics = tester.getSemantics(
          find.byKey(ServantComingSoonCardKeys.self),
        );
        expect(semantics.label, '$title، قريبا');
        expect(
          semantics,
          isSemantics(hasEnabledState: true, isEnabled: false),
        );
        handle.dispose();
      },
    );

    testWidgets('blocks taps from reaching buttons inside the child', (
      tester,
    ) async {
      const innerButtonKey = ValueKey(#innerButton);
      bool tapped = false;

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantComingSoonCard(
          title: title,
          child: SizedBox(
            width: 240,
            height: 120,
            child: Center(
              child: FilledButton(
                key: innerButtonKey,
                onPressed: () => tapped = true,
                child: const Text('افتح'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(innerButtonKey), warnIfMissed: false);
      await tester.pump();

      expect(tapped, isFalse);
    });

    testWidgets(
      'blocks keyboard focus from reaching focusable controls inside the child',
      (tester) async {
        const innerButtonKey = ValueKey(#focusableButton);
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await SpiritualNotebookTestApp.pump(
          tester,
          ServantComingSoonCard(
            title: title,
            child: SizedBox(
              width: 240,
              height: 120,
              child: Center(
                child: FilledButton(
                  key: innerButtonKey,
                  focusNode: focusNode,
                  onPressed: () {},
                  child: const Text('افتح'),
                ),
              ),
            ),
          ),
        );

        focusNode.requestFocus();
        await tester.pump();
        expect(focusNode.hasFocus, isFalse);

        final cardContext = tester.element(
          find.byKey(ServantComingSoonCardKeys.self),
        );
        FocusScope.of(cardContext).nextFocus();
        await tester.pump();
        expect(focusNode.hasFocus, isFalse);
      },
    );
  });
}
