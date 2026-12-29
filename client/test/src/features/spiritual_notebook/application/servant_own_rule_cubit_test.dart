import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_own_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_own_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  group('ServantOwnRuleCubit', () {
    late MockCoreNotebookApi notebookApi;

    const prayerItem = RuleItem(
      key: 'morning_prayer',
      type: CoreItemType.check,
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

    blocTest<ServantOwnRuleCubit, ServantOwnRuleState>(
      "loading shows the servant's own rule",
      build: () {
        when(
          () => notebookApi.getRule('profile-1'),
        ).thenAnswer((_) async => ownRule);

        return ServantOwnRuleCubit(notebookApi: notebookApi);
      },
      act: (cubit) => cubit.load('profile-1'),
      expect: () => const [ServantOwnRuleLoaded(ownRule)],
    );

    blocTest<ServantOwnRuleCubit, ServantOwnRuleState>(
      'a rule that fails to load says why',
      build: () {
        when(() => notebookApi.getRule('profile-1')).thenThrow(serverError);

        return ServantOwnRuleCubit(notebookApi: notebookApi);
      },
      act: (cubit) => cubit.load('profile-1'),
      expect: () => const [ServantOwnRuleLoadFailed(serverError)],
    );

    blocTest<ServantOwnRuleCubit, ServantOwnRuleState>(
      'loading again after a failed load shows the rule',
      build: () {
        when(
          () => notebookApi.getRule('profile-1'),
        ).thenAnswer((_) async => ownRule);

        return ServantOwnRuleCubit(notebookApi: notebookApi);
      },
      seed: () => const ServantOwnRuleLoadFailed(serverError),
      act: (cubit) => cubit.load('profile-1'),
      expect: () => const [
        ServantOwnRuleLoading(),
        ServantOwnRuleLoaded(ownRule),
      ],
    );

    blocTest<ServantOwnRuleCubit, ServantOwnRuleState>(
      'a reload that fails keeps the rule shown',
      build: () {
        when(() => notebookApi.getRule('profile-1')).thenThrow(serverError);

        return ServantOwnRuleCubit(notebookApi: notebookApi);
      },
      seed: () => const ServantOwnRuleLoaded(ownRule),
      act: (cubit) => cubit.load('profile-1'),
      expect: () => const <ServantOwnRuleState>[],
    );
  });
}
