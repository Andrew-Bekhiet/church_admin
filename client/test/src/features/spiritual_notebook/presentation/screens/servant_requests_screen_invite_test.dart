import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_requests_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_requests_invite.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/class_requests_harness.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const firstClass = ClassRequestsHarness.firstClass;
  const secondClass = ClassRequestsHarness.secondClass;
  const servants = ClassRequestsHarness.servants;

  late ClassRequestsHarness harness;

  setUpAll(ClassRequestsHarness.registerFallbacks);
  setUp(() => harness = ClassRequestsHarness());
  tearDown(() => harness.close());

  testWidgets('invites to the class picked last while the servants are '
      'selected', (tester) async {
    await harness.pumpScreen(
      tester,
      cohorts: const [firstClass, secondClass, servants],
    );
    await harness.pick(tester, secondClass);
    await harness.pick(tester, servants);

    await SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider.value(
        value: harness.bootstrap,
        child: const ServantRequestsScreen(),
      ),
      disableAnimations: true,
    );
    await harness.settle(tester);

    expect(
      tester
          .widget<ChoiceChip>(
            find.byKey(ServantRequestsInviteKeys.classFor(secondClass.id)),
          )
          .selected,
      isTrue,
    );
  });
}
