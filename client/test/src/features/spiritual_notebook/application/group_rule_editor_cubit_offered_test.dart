import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockBootstrapCubit extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

/// Where «قانون كامل» and «بند من القانون» take the program items from: the
/// items the Core offers with the cohort's rules, else the servant's own
/// program.
void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const bible = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 2,
    core: true,
  );
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  final ownProgram = ProgramCatalog.fromJson(const {
    'items': [
      {'key': 'psalms', 'type': 'count', 'target': 3, 'core': false},
    ],
  });

  late MockBootstrapCubit bootstrap;

  GroupRuleEditorCubit buildCubit({List<RuleItem>? offered}) => withClock(
    noon,
    () => GroupRuleEditorCubit(
      cohort: classCohort,
      offered: offered,
      supervisionApi: MockCoreSupervisionApi(),
    ),
  );

  void signIn({ProgramCatalog? program}) {
    when(() => bootstrap.state).thenReturn(
      SpiritualNotebookBootstrapLoaded(cohorts: const [], program: program),
    );
    initGlobalProviderContainer([
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
    ]);
  }

  setUp(() => bootstrap = MockBootstrapCubit());
  tearDown(resetGlobalProviderContainer);

  group('GroupRuleEditorCubit, the program items', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a priest with no notebook profile fills «قانون كامل» with the items '
      'the cohort offers',
      setUp: signIn,
      build: () => buildCubit(offered: const [bible, prime]),
      act: (cubit) => cubit.chooseMode(GroupRuleMode.replace),
      verify: (cubit) => expect(cubit.state.weekdays, [
        for (int day = 0; day < GroupRuleEditorState.daysPerWeek; day++)
          RuleWeekday(weekday: day, items: const [bible, prime]),
      ]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      "a priest with no notebook profile is offered the cohort's items in "
      '«بند من القانون»',
      setUp: signIn,
      build: () => buildCubit(offered: const [bible, prime]),
      verify: (cubit) =>
          expect(cubit.state.programItemsToAdd, const [bible, prime]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      "from an older Core that offers nothing, the servant's own program "
      'gives the items',
      setUp: () => signIn(program: ownProgram),
      build: buildCubit,
      verify: (cubit) => expect(cubit.state.programItems, [
        for (final def in ownProgram.items) def.ruleItem,
      ]),
    );
  });
}
