import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_followers_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const followers = [
    FollowerView(
      name: 'أبونا بيشوي',
      role: FollowerRole.servant,
      permissions: [CoreServantPermission.view],
    ),
    FollowerView(
      name: 'مينا عادل',
      role: FollowerRole.servant,
      permissions: [CoreServantPermission.setRule],
    ),
  ];
  Future<void> pumpCard(
    WidgetTester tester, {
    required bool showsWhoReadsAnswers,
  }) => SpiritualNotebookTestApp.pump(
    tester,
    SingleChildScrollView(
      child: ServantFollowersCard(
        followers: followers,
        showsWhoReadsAnswers: showsWhoReadsAnswers,
      ),
    ),
  );

  Finder readsAnswers(int index) =>
      find.byKey(ServantFollowersCardKeys.readsAnswersFor(index));

  group('Who reads the shared answers', () {
    testWidgets(
      'is said of a follower who sees the notebook, and of no other',
      (
        tester,
      ) async {
        await pumpCard(tester, showsWhoReadsAnswers: true);

        expect(readsAnswers(0), findsOneWidget);
        expect(readsAnswers(1), findsNothing);
      },
    );

    testWidgets('is not said where answers are not shown', (tester) async {
      await pumpCard(tester, showsWhoReadsAnswers: false);

      expect(readsAnswers(0), findsNothing);
    });

    testWidgets('fits a small phone with large text', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await pumpCard(tester, showsWhoReadsAnswers: true);

      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  });
}
