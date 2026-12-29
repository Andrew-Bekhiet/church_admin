import 'package:church_admin/src/features/home/presentation/widgets/home_notebook_today_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../utils.dart';
import '../../support/home_core_fixture.dart';
import '../../support/home_screen_harness.dart';

void main() {
  late HomeScreenHarness harness;

  setUp(() {
    harness = HomeScreenHarness()
      ..reduceMotion = true
      ..signInAs(HomeCoreFixture.servant);
    harness.core
      ..profile = HomeCoreFixture.notebookProfile
      ..sessionFailure = const CoreNetworkException(message: 'Offline');
  });

  tearDown(defaultTearDown);

  group('«نوتتي النهارده» after the Core was out of reach at launch', () {
    testWidgets('shows once the network comes back', (tester) async {
      await harness.pump(tester);
      expect(find.byKey(HomeNotebookTodayCardKeys.self), findsNothing);
      harness.core.sessionFailure = null;

      harness.core.reconnect();
      await tester.pumpAndSettle();

      expect(find.byKey(HomeNotebookTodayCardKeys.self), findsOneWidget);

      await harness.unmount(tester);
    });

    testWidgets('shows once the servant comes back to the app', (
      tester,
    ) async {
      await harness.pump(tester);
      expect(find.byKey(HomeNotebookTodayCardKeys.self), findsNothing);
      harness
        ..core.sessionFailure = null
        ..moveAppToBackground(tester)
        ..returnAppToInactive(tester)
        ..resumeApp(tester);
      await tester.pumpAndSettle();

      expect(find.byKey(HomeNotebookTodayCardKeys.self), findsOneWidget);

      await harness.unmount(tester);
    });
  });
}
