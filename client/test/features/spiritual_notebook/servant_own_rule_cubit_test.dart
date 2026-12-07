import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  group('ServantOwnRuleCubit', () {
    late MockCoreNotebookApi notebookApi;

    const prayerItem = RuleItem(
      key: 'morning_prayer',
      type: 'check',
      target: 1,
      core: true,
    );
    const ownRule = RuleView(
      source: RuleSource.program,
      setByKind: 'program',
      weekdays: [
        RuleWeekday(weekday: 1, items: [prayerItem]),
      ],
      offeredItems: [prayerItem],
    );
    const serverError = CoreServerException(
      code: 'internal',
      message: 'raw error',
      statusCode: 500,
    );

    setUp(() {
      notebookApi = MockCoreNotebookApi();
    });

    blocTest<ServantOwnRuleCubit, ServantRuleState>(
      'loading the servant own rule populates rule while keeping editing disabled',
      build: () {
        when(
          () => notebookApi.getRule('profile-1'),
        ).thenAnswer((_) async => ownRule);

        return ServantOwnRuleCubit(notebookApi: notebookApi);
      },
      act: (cubit) => cubit.load('profile-1'),
      expect: () => const [
        ServantRuleState(isLoading: true, canEdit: false),
        ServantRuleState(canEdit: false, rule: ownRule),
      ],
    );

    blocTest<ServantOwnRuleCubit, ServantRuleState>(
      'loading the servant own rule emits a sanitized error message on API failure',
      build: () {
        when(() => notebookApi.getRule('profile-1')).thenThrow(serverError);

        return ServantOwnRuleCubit(notebookApi: notebookApi);
      },
      act: (cubit) => cubit.load('profile-1'),
      expect: () => [
        const ServantRuleState(isLoading: true, canEdit: false),
        ServantRuleState(canEdit: false, errorMessage: serverError.userMessage),
      ],
    );
  });
}
