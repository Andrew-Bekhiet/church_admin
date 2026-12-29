import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_notebook_cubit_fixture.dart';

void main() {
  const day = ServantNotebookCubitFixture.day;
  const profile = ServantNotebookCubitFixture.profile;
  final written = ServantNotebookCubitFixture.tickedDay;

  late ServantNotebookCubitFixture fixture;

  setUpAll(ServantNotebookCubitFixture.registerFallbacks);

  setUp(() {
    fixture = ServantNotebookCubitFixture()..stubLoading();
  });

  tearDown(() => fixture.dispose());

  blocTest<ServantNotebookCubit, ServantNotebookState>(
    'a day written elsewhere stays when loading it again fails',
    build: () => fixture.buildCubit(),
    act: (cubit) async {
      await pumpEventQueue();
      when(
        () => fixture.notebookApi.getDay(profile.id, day),
      ).thenThrow(ServantNotebookCubitFixture.serverError);
      cubit.showDay(written, itemKey: 'prayer_prime');
      await cubit.refresh();
    },
    verify: (cubit) => expect(
      cubit.state,
      isA<ServantNotebookLoaded>().having(
        (state) => state.dayView,
        'dayView',
        written,
      ),
    ),
  );

  blocTest<ServantNotebookCubit, ServantNotebookState>(
    'a loading begun before a day was written does not take it back',
    build: () => fixture.buildCubit(),
    act: (cubit) async {
      await pumpEventQueue();
      final stale = Completer<DayView>();
      when(
        () => fixture.notebookApi.getDay(profile.id, day),
      ).thenAnswer((_) => stale.future);
      final refreshing = cubit.refresh();
      await pumpEventQueue();
      cubit.showDay(written, itemKey: 'prayer_prime');
      stale.complete(ServantNotebookCubitFixture.initialDay);
      await refreshing;
    },
    verify: (cubit) => expect(
      (cubit.state as ServantNotebookLoaded).dayView,
      written,
    ),
  );

  blocTest<ServantNotebookCubit, ServantNotebookState>(
    'a day other than the one shown is not drawn over it',
    build: () => fixture.buildCubit(),
    act: (cubit) async {
      await pumpEventQueue();
      cubit.showDay(
        itemKey: 'prayer_prime',
        DayView(
          day: '2026-11-30',
          editable: false,
          complete: false,
          items: const [],
          progress: ServantNotebookCubitFixture.progress,
        ),
      );
    },
    verify: (cubit) => expect(
      (cubit.state as ServantNotebookLoaded).dayView,
      ServantNotebookCubitFixture.initialDay,
    ),
  );
}
