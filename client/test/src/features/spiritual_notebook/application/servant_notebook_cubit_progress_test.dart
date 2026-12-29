import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_notebook_cubit_fixture.dart';

void main() {
  const day = ServantNotebookCubitFixture.day;
  const profile = ServantNotebookCubitFixture.profile;
  const prime = ServantNotebookCubitFixture.prime;
  final serverDay = ServantNotebookCubitFixture.serverDay;
  const yesterday = DayRangeItem(
    day: '2026-11-30',
    complete: true,
    marked: true,
  );

  late ServantNotebookCubitFixture fixture;

  setUpAll(ServantNotebookCubitFixture.registerFallbacks);

  setUp(() {
    fixture = ServantNotebookCubitFixture()..stubLoading();
    when(
      () => fixture.notebookApi.getDayRange(
        profile.id,
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer(
      (_) async => const [
        yesterday,
        DayRangeItem(day: day, complete: false, marked: false),
      ],
    );
  });

  tearDown(() => fixture.dispose());

  List<DayRangeItem> weekOf(ServantNotebookState state) => switch (state) {
    ServantNotebookLoaded(:final weekDays) => weekDays,
    _ => const [],
  };

  group('ServantNotebookCubit keeping the week current', () {
    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark that completes the day shows it complete in the week at once',
      setUp: () => fixture.stubMark(value: 1, answer: () async => serverDay),
      build: () => fixture.buildCubit(),
      act: (cubit) => fixture.mark(cubit, 1),
      verify: (cubit) => expect(weekOf(cubit.state), const [
        yesterday,
        DayRangeItem(day: day, complete: true, marked: true),
      ]),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a first mark shows the day marked in the week before it is complete',
      setUp: () => fixture.stubMark(
        value: 1,
        answer: () async => DayView(
          day: day,
          editable: true,
          complete: false,
          items: [prime.copyWith(value: 1)],
          progress: serverDay.progress,
        ),
      ),
      build: () => fixture.buildCubit(),
      act: (cubit) => fixture.mark(cubit, 1),
      verify: (cubit) => expect(
        weekOf(cubit.state).last,
        const DayRangeItem(day: day, complete: false, marked: true),
      ),
    );
  });
}
