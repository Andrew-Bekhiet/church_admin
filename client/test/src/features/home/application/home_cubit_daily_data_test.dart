import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/home/domain/models/home_daily_data_type.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../utils.dart';
import '../support/fake_home_daily_data_repository.dart';
import '../support/home_cubit_fixture.dart';

void main() {
  late HomeCubitFixture fixture;

  setUp(() => fixture = HomeCubitFixture());

  tearDown(defaultTearDown);

  group('daily data', () {
    blocTest<HomeCubit, HomeState>(
      'shows the verse, sneksar and saying on start',
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) {
        final dailyData = cubit.state.dailyData;

        expect(dailyData?.verse, fixture.dailyData.verse);
        expect(dailyData?.sneksar, fixture.dailyData.sneksar);
        expect(dailyData?.saying, fixture.dailyData.saying);
      },
    );

    final pendingBirthdays = Completer<List<String>>();
    blocTest<HomeCubit, HomeState>(
      'shows the daily texts before the birthdays have loaded',
      setUp: () => fixture = HomeCubitFixture(
        dailyData: FakeHomeDailyDataRepository(
          loadBirthdays: () => pendingBirthdays.future,
        ),
      ),
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) {
        expect(cubit.state.dailyData?.verse, fixture.dailyData.verse);
        expect(cubit.state.birthdays, isNull);
      },
      tearDown: () => pendingBirthdays.complete([]),
    );

    blocTest<HomeCubit, HomeState>(
      'carries the birthdays query for opening advanced search',
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) => expect(
        cubit.state.birthdays?.query,
        fixture.dailyData.birthdaysQuery,
      ),
    );

    blocTest<HomeCubit, HomeState>(
      'shows no birthdays text when nobody has a birthday today',
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.birthdays?.preview, isEmpty),
    );

    blocTest<HomeCubit, HomeState>(
      'asking for another verse replaces only the verse',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.showAnotherDailyText(HomeDailyDataType.verse),
      wait: Duration.zero,
      verify: (cubit) {
        final dailyData = cubit.state.dailyData;

        expect(dailyData?.verse, fixture.dailyData.refreshedVerse);
        expect(dailyData?.saying, fixture.dailyData.saying);
        expect(dailyData?.sneksar, fixture.dailyData.sneksar);
      },
    );

    blocTest<HomeCubit, HomeState>(
      'asking for another saying replaces only the saying',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.showAnotherDailyText(HomeDailyDataType.saying),
      wait: Duration.zero,
      verify: (cubit) {
        final dailyData = cubit.state.dailyData;

        expect(dailyData?.saying, fixture.dailyData.refreshedSaying);
        expect(dailyData?.verse, fixture.dailyData.verse);
        expect(dailyData?.sneksar, fixture.dailyData.sneksar);
      },
    );

    blocTest<HomeCubit, HomeState>(
      'asking for the sneksar again keeps todays sneksar',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.showAnotherDailyText(HomeDailyDataType.sneksar),
      wait: Duration.zero,
      verify: (cubit) =>
          expect(cubit.state.dailyData?.sneksar, fixture.dailyData.sneksar),
    );

    blocTest<HomeCubit, HomeState>(
      'asking for another verse keeps the loaded birthdays',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await pumpEventQueue();
        cubit.showAnotherDailyText(HomeDailyDataType.verse);
      },
      wait: Duration.zero,
      verify: (cubit) => expect(
        cubit.state.birthdays?.query,
        fixture.dailyData.birthdaysQuery,
      ),
    );
  });

  group('hero', () {
    blocTest<HomeCubit, HomeState>(
      'shows snowfall during the christmas season',
      build: () =>
          withClock(Clock.fixed(DateTime(2026, 12, 26)), fixture.buildCubit),
      verify: (cubit) => expect(cubit.state.hero.showsSnowfall, isTrue),
    );

    blocTest<HomeCubit, HomeState>(
      'shows no snowfall outside the christmas season',
      build: () =>
          withClock(Clock.fixed(DateTime(2026, 7)), fixture.buildCubit),
      verify: (cubit) => expect(cubit.state.hero.showsSnowfall, isFalse),
    );
  });
}
