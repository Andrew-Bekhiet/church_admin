import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_medals_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_own_medals_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

void main() {
  const profile = ServantNotebookCubitFixture.profile;
  const ownTitle = 'أوسمتي';
  const noMedals = MedalCollection(earned: [], locked: []);

  late MockCoreNotebookApi notebookApi;

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  /// His medals come once [medals] completes.
  void answerMedals(Completer<MedalCollection> medals) => when(
    () => notebookApi.getMedals(profile.id),
  ).thenAnswer((_) => medals.future);

  setUp(() {
    notebookApi = MockCoreNotebookApi();
    initGlobalProviderContainer([
      coreNotebookApiProvider.overrideWithValue(notebookApi),
    ]);
  });

  tearDown(resetGlobalProviderContainer);

  group('ServantOwnMedalsScreen', () {
    testWidgets('his medals hold their place while they are read', (
      tester,
    ) async {
      answerMedals(Completer());

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantOwnMedalsScreen(profileId: profile.id),
      );

      expect(
        find.descendant(
          of: find.byKey(ServantOwnMedalsScreenKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('reads «أوسمتي» while his medals load', (tester) async {
      answerMedals(Completer());
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantOwnMedalsScreen(profileId: profile.id),
      );

      expect(textOf(tester, ServantOwnMedalsScreenKeys.title), ownTitle);
    });

    testWidgets('still reads «أوسمتي» once his medals have loaded', (
      tester,
    ) async {
      final medals = Completer<MedalCollection>();
      answerMedals(medals);
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantOwnMedalsScreen(profileId: profile.id),
      );

      medals.complete(noMedals);
      await tester.pumpAndSettle();

      expect(textOf(tester, ServantMemberMedalsScreenKeys.title), ownTitle);
    });
  });
}
