import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

void main() {
  const profile = ServantNotebookCubitFixture.profile;
  late MockCoreNotebookApi notebookApi;
  late MockSpiritualNotebookBootstrapCubit bootstrap;

  Future<void> pumpScreenWhile(
    WidgetTester tester,
    SpiritualNotebookBootstrapState state,
  ) {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: state,
    );

    return SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider<SpiritualNotebookBootstrapCubit>.value(
        value: bootstrap,
        child: const ServantAccountScreen(),
      ),
    );
  }

  setUp(() {
    notebookApi = MockCoreNotebookApi();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    initGlobalProviderContainer([
      coreNotebookApiProvider.overrideWithValue(notebookApi),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
    ]);
  });

  tearDown(resetGlobalProviderContainer);

  group('ServantAccountScreen', () {
    testWidgets('«حسابي» holds its place while the account is read', (
      tester,
    ) async {
      await pumpScreenWhile(tester, const SpiritualNotebookBootstrapLoading());

      expect(
        find.descendant(
          of: find.byKey(ServantAccountScreenKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('«حسابي» holds its place while what it lists is read', (
      tester,
    ) async {
      when(
        () => notebookApi.getFollowers(profile.id),
      ).thenAnswer((_) => Completer<Never>().future);
      when(
        () => notebookApi.getInbox(profile.id),
      ).thenAnswer((_) => Completer<Never>().future);
      when(
        () => notebookApi.getNotificationPrefs(profile.id),
      ).thenAnswer((_) => Completer<Never>().future);
      when(
        () => notebookApi.getItemReminders(profile.id),
      ).thenAnswer((_) => Completer<Never>().future);

      await pumpScreenWhile(
        tester,
        const SpiritualNotebookBootstrapLoaded(cohorts: [], profile: profile),
      );

      expect(
        find.descendant(
          of: find.byKey(ServantAccountScreenKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });
  });
}
