import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_mark_queue.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_notebook_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_sacrament_buttons.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip_day.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

class MockConnectivityService extends Mock implements ConnectivityService {}

/// The notebook while a sacrament is recorded or a picked day is read.
void main() {
  const profile = ServantNotebookCubitFixture.profile;
  const offline = CoreNetworkException(message: 'Offline');

  late MockCoreNotebookApi notebookApi;
  late MockSpiritualNotebookBootstrapCubit bootstrap;
  late DayView today;
  late String otherDay;

  setUpAll(ServantNotebookCubitFixture.registerFallbacks);

  setUp(() {
    final now = CairoDay.today();
    today = DayView(
      day: now.wire,
      editable: true,
      complete: false,
      items: const [ServantNotebookCubitFixture.prime],
      progress: ServantNotebookCubitFixture.progress,
    );
    otherDay = now.plusDays(-1).wire;
    notebookApi = MockCoreNotebookApi();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [],
        profile: profile,
      ),
    );
    when(
      () => notebookApi.getDay(profile.id, now.wire),
    ).thenAnswer((_) async => today);
    when(
      () => notebookApi.getDayRange(
        profile.id,
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer(
      (_) async => [
        DayRangeItem(day: otherDay, complete: false, marked: false),
        DayRangeItem(day: now.wire, complete: false, marked: false),
      ],
    );
    final connectivity = MockConnectivityService();
    when(
      () => connectivity.connectivityStream,
    ).thenAnswer((_) => BehaviorSubject.seeded(true).stream);
    SharedPreferences.setMockInitialValues({});
    initGlobalProviderContainer([
      coreNotebookApiProvider.overrideWithValue(notebookApi),
      offlineMarkQueueProvider.overrideWithValue(OfflineMarkQueue()),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(FakeFeatureFlagsRepo()),
      connectivityServiceProvider.overrideWithValue(connectivity),
    ]);
  });
  tearDown(resetGlobalProviderContainer);

  Future<void> open(WidgetTester tester) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      BlocProvider<SpiritualNotebookBootstrapCubit>.value(
        value: bootstrap,
        child: const ServantNotebookScreen(),
      ),
      disableAnimations: true,
    );
    await tester.pumpAndSettle();
  }

  for (final succeeds in [true, false]) {
    final end = succeeds ? 'the Core answers' : 'the Core fails';

    for (final (words, pressed, waiting, progress) in [
      (
        '«التناول»',
        ServantSacramentButtonsKeys.communionButton,
        ServantSacramentButtonsKeys.confessionButton,
        ServantSacramentButtonsKeys.communionProgress,
      ),
      (
        '«الاعتراف»',
        ServantSacramentButtonsKeys.confessionButton,
        ServantSacramentButtonsKeys.communionButton,
        ServantSacramentButtonsKeys.confessionProgress,
      ),
    ]) {
      testWidgets('$words turns, the other waits, and it is sent once until '
          '$end', (tester) async {
        final answer = Completer<SacramentResult>();
        Future<SacramentResult> send() => notebookApi.recordSacrament(
          profileId: profile.id,
          opId: any(named: 'opId'),
          kind: any(named: 'kind'),
          date: any(named: 'date'),
        );
        when(send).thenAnswer((_) => answer.future);
        await open(tester);
        final button = find.byKey(pressed);
        await tester.scrollUntilVisible(
          button,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        final size = tester.getSize(button);

        await tester.tap(button);
        await tester.pump();
        await tester.tap(button, warnIfMissed: false);
        await tester.tap(find.byKey(waiting), warnIfMissed: false);
        await tester.pump();

        expect(find.byKey(progress), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(tester.getSize(button), size);
        expect(
          tester.widget<OutlinedButton>(find.byKey(waiting)).onPressed,
          isNull,
        );

        if (succeeds) {
          answer.complete(
            const SacramentResult(
              kind: 'communion',
              date: '2026-12-09',
              source: 'self',
            ),
          );
        } else {
          answer.completeError(offline);
        }
        await tester.pumpAndSettle();

        expect(find.byKey(progress), findsNothing);
        verify(send).called(1);
      });
    }

    testWidgets('a picked day turns in the week and is read once until $end', (
      tester,
    ) async {
      final answer = Completer<DayView>();
      when(
        () => notebookApi.getDay(profile.id, otherDay),
      ).thenAnswer((_) => answer.future);
      await open(tester);
      final picked = find.byKey(ServantWeekStripKeys.dayFor(otherDay));
      await tester.ensureVisible(picked);
      await tester.pumpAndSettle();
      final spinner = find.byKey(
        ServantWeekStripDayKeys.progressFor(otherDay),
      );
      final size = tester.getSize(picked);

      await tester.tap(picked);
      await tester.pump();
      await tester.tap(picked, warnIfMissed: false);
      await tester.pump();

      expect(spinner, findsOneWidget);
      expect(tester.getSize(picked), size);
      // It turns on the selected day's fill.
      expect(
        tester.widget<CircularProgressIndicator>(spinner).color,
        ColorScheme.of(tester.element(spinner)).onPrimaryContainer,
      );

      if (succeeds) {
        answer.complete(
          DayView(
            day: otherDay,
            editable: false,
            complete: false,
            items: const [],
            progress: ServantNotebookCubitFixture.progress,
          ),
        );
      } else {
        answer.completeError(offline);
      }
      await tester.pumpAndSettle();

      expect(spinner, findsNothing);
      verify(() => notebookApi.getDay(profile.id, otherDay)).called(1);
    });
  }
}
