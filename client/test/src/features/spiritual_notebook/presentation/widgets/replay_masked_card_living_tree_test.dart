import 'package:church_admin/src/core/widgets/session_replay_mask.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/replay_masked_card_living_tree.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  testWidgets('the tree sits under a session replay mask', (tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      const ReplayMaskedCardLivingTree(
        input: TreeInput(stage: TreeStage.young, thirst: Thirst.watered),
      ),
      disableAnimations: true,
    );

    expect(
      find.ancestor(
        of: find.byType(LivingTree),
        matching: find.byType(SessionReplayMask),
      ),
      findsOneWidget,
    );
  });
}
