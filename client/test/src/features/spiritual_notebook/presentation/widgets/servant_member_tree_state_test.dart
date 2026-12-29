import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_tree_state.dart';
import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('ServantMemberTreeState', () {
    testWidgets(
      'shows «مفيش شجرة لسه», neutral tint, and ignores thirstyFor when stage is zero',
      (tester) async {
        final handle = tester.ensureSemantics();

        await SpiritualNotebookTestApp.pump(
          tester,
          const Center(
            child: ServantMemberTreeState(
              stage: 0,
              thirstState: TreeThirstState.none,
              shapeLabel: 'بذرة',
              thirstyFor: '٣ أيام',
            ),
          ),
        );

        final context = tester.element(
          find.byKey(ServantMemberTreeStateKeys.self),
        );
        final notebookColors = SpiritualNotebookColors.of(context);
        final icon = tester.widget<Icon>(
          find.byKey(ServantMemberTreeStateKeys.icon),
        );
        final label = tester.widget<Text>(
          find.byKey(ServantMemberTreeStateKeys.label),
        );
        final semantics = tester.getSemantics(
          find.byKey(ServantMemberTreeStateKeys.self),
        );

        expect(icon.color, notebookColors.thirstColor(TreeThirstState.none));
        expect(label.textSpan?.toPlainText(), 'مفيش شجرة لسه');
        expect(semantics.label, 'مفيش شجرة لسه');
        handle.dispose();
      },
    );

    for (final state in TreeThirstState.values.whereNot(
      (state) => state == TreeThirstState.none,
    )) {
      testWidgets("tints the tree as the Core's ${state.name} state says", (
        tester,
      ) async {
        await SpiritualNotebookTestApp.pump(
          tester,
          Center(
            child: ServantMemberTreeState(
              stage: 4,
              thirstState: state,
              shapeLabel: 'شجرة مورقة',
            ),
          ),
        );

        final icon = find.byKey(ServantMemberTreeStateKeys.icon);
        expect(
          tester.widget<Icon>(icon).color,
          SpiritualNotebookColors.of(tester.element(icon)).thirstColor(state),
        );
      });
    }

    testWidgets(
      'names the shape and shows «عطشانة من …» when given',
      (tester) async {
        const shapeLabel = 'شتلة';
        const thirstyFor = 'يومين';
        final handle = tester.ensureSemantics();

        await SpiritualNotebookTestApp.pump(
          tester,
          const Center(
            child: ServantMemberTreeState(
              stage: 2,
              thirstState: TreeThirstState.thirsty,
              shapeLabel: shapeLabel,
              thirstyFor: thirstyFor,
            ),
          ),
        );

        final label = tester.widget<Text>(
          find.byKey(ServantMemberTreeStateKeys.label),
        );
        final semantics = tester.getSemantics(
          find.byKey(ServantMemberTreeStateKeys.self),
        );

        expect(
          label.textSpan?.toPlainText(),
          '$shapeLabel · عطشانة من $thirstyFor',
        );
        expect(semantics.label, '$shapeLabel، عطشانة من $thirstyFor');
        handle.dispose();
      },
    );

    testWidgets('names only the shape of a watered tree', (tester) async {
      const shapeLabel = 'شجرة كبيرة';

      await SpiritualNotebookTestApp.pump(
        tester,
        const Center(
          child: ServantMemberTreeState(
            stage: 5,
            thirstState: TreeThirstState.watered,
            shapeLabel: shapeLabel,
          ),
        ),
      );

      expect(
        tester
            .widget<Text>(find.byKey(ServantMemberTreeStateKeys.label))
            .textSpan
            ?.toPlainText(),
        shapeLabel,
      );
    });

    testWidgets(
      'ellipsizes on a single line in narrow space without wrapping',
      (tester) async {
        const chip = ServantMemberTreeState(
          stage: 4,
          thirstState: TreeThirstState.thirsty,
          shapeLabel: 'شجرة مورقة كبيرة جداً',
          thirstyFor: 'أربعة أيام كاملة',
        );

        await SpiritualNotebookTestApp.pump(tester, const Center(child: chip));
        final wideHeight = tester
            .getSize(find.byKey(ServantMemberTreeStateKeys.chip))
            .height;

        await SpiritualNotebookTestApp.pump(
          tester,
          const Center(child: SizedBox(width: 120, child: chip)),
        );
        final narrowSize = tester.getSize(
          find.byKey(ServantMemberTreeStateKeys.chip),
        );
        final label = tester.widget<Text>(
          find.byKey(ServantMemberTreeStateKeys.label),
        );

        expect(narrowSize.width, lessThanOrEqualTo(120));
        expect(narrowSize.height, wideHeight);
        expect(label.maxLines, 1);
        expect(label.overflow, TextOverflow.ellipsis);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
