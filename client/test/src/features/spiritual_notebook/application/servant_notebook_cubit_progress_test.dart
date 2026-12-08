import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_notebook_cubit_fixture.dart';

void main() {
  const day = ServantNotebookCubitFixture.day;
  const profile = ServantNotebookCubitFixture.profile;
  const prime = ServantNotebookCubitFixture.prime;
  const medals = ServantNotebookCubitFixture.medals;
  final serverDay = ServantNotebookCubitFixture.serverDay;
  const yesterday = DayRangeItem(
    day: '2026-11-30',
    complete: true,
    marked: true,
  );
  const newMedals = MedalCollection(
    earned: [],
    locked: [
      LockedMedal(
        key: 'streak_7',
        category: 'streak',
        grade: 'bronze',
        progress: MedalProgress(value: 2, goal: 7),
      ),
    ],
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

  MedalCollection? medalsOf(ServantNotebookState state) => switch (state) {
    ServantNotebookLoaded(:final medals) => medals,
    _ => null,
  };

  /// The Core moved the servant's streak with the mark.
  final movedOn = DayView(
    day: day,
    editable: true,
    complete: true,
    items: serverDay.items,
    progress: ProgressSnapshot.fromJson(const {
      'streak': 2,
      'complete_days': 2,
    }),
  );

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

  group('ServantNotebookCubit keeping the medals current', () {
    void answerMedals(List<Future<MedalCollection> Function()> answers) => when(
      () => fixture.notebookApi.getMedals(profile.id),
    ).thenAnswer((_) => answers.removeAt(0)());

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark that moves his progress brings the medals as they are now',
      setUp: () {
        answerMedals([() async => medals, () async => newMedals]);
        fixture.stubMark(value: 1, answer: () async => movedOn);
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await fixture.mark(cubit, 1);
        await pumpEventQueue();
      },
      verify: (cubit) => expect(medalsOf(cubit.state), newMedals),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'medals that cannot be read again leave the shown ones and the day',
      setUp: () {
        answerMedals([
          () async => medals,
          () async => throw ServantNotebookCubitFixture.serverError,
        ]);
        fixture.stubMark(value: 1, answer: () async => movedOn);
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await fixture.mark(cubit, 1);
        await pumpEventQueue();
      },
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantNotebookLoaded>()
            .having((s) => s.medals, 'medals', medals)
            .having((s) => s.dayView, 'day', movedOn),
      ),
    );
  });
}
