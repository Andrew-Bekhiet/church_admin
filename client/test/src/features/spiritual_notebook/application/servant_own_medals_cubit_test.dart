import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  group('ServantOwnMedalsCubit', () {
    late MockCoreNotebookApi notebookApi;

    const profileId = 'profile-1';
    const ownMedals = MedalCollection(
      earned: [
        EarnedMedal(
          key: 'streak_7',
          category: 'streak',
          grade: 'bronze',
          awardedOn: '2026-11-30',
        ),
      ],
      locked: [],
    );
    const serverError = CoreServerException(
      code: 'internal',
      message: 'raw error',
      statusCode: 500,
    );

    setUp(() {
      notebookApi = MockCoreNotebookApi();
    });

    blocTest<ServantOwnMedalsCubit, ServantOwnMedalsState>(
      "loading shows the servant's own medals",
      build: () {
        when(
          () => notebookApi.getMedals(profileId),
        ).thenAnswer((_) async => ownMedals);

        return ServantOwnMedalsCubit(notebookApi: notebookApi);
      },
      act: (cubit) => cubit.load(profileId),
      expect: () => const [ServantOwnMedalsLoaded(ownMedals)],
    );

    blocTest<ServantOwnMedalsCubit, ServantOwnMedalsState>(
      'medals that fail to load say why',
      build: () {
        when(() => notebookApi.getMedals(profileId)).thenThrow(serverError);

        return ServantOwnMedalsCubit(notebookApi: notebookApi);
      },
      act: (cubit) => cubit.load(profileId),
      expect: () => const [ServantOwnMedalsLoadFailed(serverError)],
    );

    blocTest<ServantOwnMedalsCubit, ServantOwnMedalsState>(
      'loading again after a failed load shows the medals',
      build: () {
        when(
          () => notebookApi.getMedals(profileId),
        ).thenAnswer((_) async => ownMedals);

        return ServantOwnMedalsCubit(notebookApi: notebookApi);
      },
      seed: () => const ServantOwnMedalsLoadFailed(serverError),
      act: (cubit) => cubit.load(profileId),
      expect: () => const [
        ServantOwnMedalsLoading(),
        ServantOwnMedalsLoaded(ownMedals),
      ],
    );
  });
}
