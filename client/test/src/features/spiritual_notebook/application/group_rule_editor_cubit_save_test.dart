import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

/// Saving «قانون جديد» or «تعديل»: what reaches the Core, and the op_id kept
/// across retries.
void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  const today = CairoDay(year: 2026, month: 12, day: 10);

  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const acts = BibleBook(
    code: 'ACT',
    name: 'أعمال الرسل',
    chapters: 28,
    testament: BibleTestament.newTestament,
  );
  const readingActs = NewReadingItem(
    book: acts,
    fromChapter: 1,
    toChapter: 28,
    chaptersPerDay: 1,
  );
  const metanoia = RuleItem(
    key: 'metanoia',
    type: CoreItemType.count,
    target: 10,
    core: false,
  );
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const savedRule = GroupRule(
    id: 'rule-1',
    cohortId: 'cohort-1',
    cohortName: 'فصل رابعة',
    audiences: [GroupAudience.members],
    mode: GroupRuleMode.add,
    startsOn: '2026-12-10',
    canEdit: true,
    reaches: 28,
    current: GroupRuleVersion(effectiveDate: '2026-12-10', weekdays: []),
  );
  final datedRule = GroupRule(
    id: 'rule-1',
    cohortId: 'cohort-1',
    cohortName: 'فصل رابعة',
    audiences: const [GroupAudience.members],
    mode: GroupRuleMode.add,
    startsOn: '2026-12-01',
    endsOn: '2026-12-31',
    canEdit: true,
    reaches: 28,
    current: const GroupRuleVersion(
      effectiveDate: '2026-12-01',
      weekdays: [
        RuleWeekday(weekday: 0, items: [prime]),
      ],
    ),
    next: GroupRuleVersion(
      effectiveDate: '2026-12-20',
      weekdays: [
        for (final day in [0, 1, 2, 3, 4, 5, 6])
          RuleWeekday(weekday: day, items: const [metanoia]),
      ],
    ),
  );
  const offline = CoreNetworkException(message: 'offline');

  late MockCoreSupervisionApi supervisionApi;

  GroupRuleEditorCubit buildCubit({GroupRule? rule}) => withClock(
    noon,
    () => GroupRuleEditorCubit(
      cohort: classCohort,
      rule: rule,
      programItems: const [],
      supervisionApi: supervisionApi,
    ),
  );

  void answerCreate(Future<GroupRule> Function() answer) => when(
    () => supervisionApi.createCohortRule(
      cohortId: any(named: 'cohortId'),
      opId: any(named: 'opId'),
      audiences: any(named: 'audiences'),
      mode: any(named: 'mode'),
      startsOn: any(named: 'startsOn'),
      weekdays: any(named: 'weekdays'),
      endsOn: any(named: 'endsOn'),
    ),
  ).thenAnswer((_) => answer());

  void answerEdit() => when(
    () => supervisionApi.editCohortRule(
      cohortId: any(named: 'cohortId'),
      ruleId: any(named: 'ruleId'),
      opId: any(named: 'opId'),
      effectiveDate: any(named: 'effectiveDate'),
      weekdays: any(named: 'weekdays'),
      endsOn: any(named: 'endsOn'),
      mode: any(named: 'mode'),
    ),
  ).thenAnswer((_) async => savedRule);

  List<Object?> capturedOpIds() => verify(
    () => supervisionApi.createCohortRule(
      cohortId: any(named: 'cohortId'),
      opId: captureAny(named: 'opId'),
      audiences: any(named: 'audiences'),
      mode: any(named: 'mode'),
      startsOn: any(named: 'startsOn'),
      weekdays: any(named: 'weekdays'),
      endsOn: any(named: 'endsOn'),
    ),
  ).captured;

  /// What the edit sent: the effective date, the last day and the kind.
  (Object?, Object?, Object?) capturedEdit() {
    final captured = verify(
      () => supervisionApi.editCohortRule(
        cohortId: classCohort.id,
        ruleId: datedRule.id,
        opId: any(named: 'opId'),
        effectiveDate: captureAny(named: 'effectiveDate'),
        weekdays: any(named: 'weekdays'),
        endsOn: captureAny(named: 'endsOn'),
        mode: captureAny(named: 'mode'),
      ),
    ).captured;

    return (captured[0], captured[1], captured[2]);
  }

  setUpAll(() {
    registerFallbackValue(GroupRuleMode.add);
    registerFallbackValue(const KeepEndsOn());
  });

  setUp(() => supervisionApi = MockCoreSupervisionApi());

  group('GroupRuleEditorCubit, saving a new rule', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'sends the class, its audience, its kind, its dates and a reading '
      'starting on the first day',
      build: () {
        answerCreate(() async => savedRule);

        return buildCubit();
      },
      act: (cubit) async {
        cubit
          ..addItem(readingActs)
          ..chooseStart(today.plusDays(1))
          ..chooseEnd(today.plusDays(30));
        await cubit.save();
      },
      verify: (cubit) {
        final reading = cubit.state.items.single;
        verify(
          () => supervisionApi.createCohortRule(
            cohortId: classCohort.id,
            opId: any(named: 'opId'),
            audiences: [GroupAudience.members],
            mode: GroupRuleMode.add,
            startsOn: today.plusDays(1).wire,
            endsOn: today.plusDays(30).wire,
            weekdays: [
              for (final day in [0, 1, 2, 3, 4, 5, 6])
                RuleWeekday(
                  weekday: day,
                  items: [reading.withReadingStart(today.plusDays(1).wire)],
                ),
            ],
          ),
        ).called(1);
      },
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a saved rule closes the editor with the rule the Core answered',
      build: () {
        answerCreate(() async => savedRule);

        return buildCubit();
      },
      act: (cubit) async {
        cubit.addItem(readingActs);
        await cubit.save();
      },
      verify: (cubit) => expect(
        cubit.state,
        isA<GroupRuleEditorSaved>().having((s) => s.saved, 'saved', savedRule),
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'saving again after a lost answer sends the same op_id',
      build: () {
        answerCreate(() async => throw offline);

        return buildCubit();
      },
      act: (cubit) async {
        cubit.addItem(readingActs);
        await cubit.save();
        await cubit.save();
      },
      verify: (_) => expect(capturedOpIds().toSet(), hasLength(1)),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'saving a changed draft after a failure sends a new op_id',
      build: () {
        answerCreate(() async => throw offline);

        return buildCubit();
      },
      act: (cubit) async {
        cubit.addItem(readingActs);
        await cubit.save();
        cubit.chooseStart(today.plusDays(1));
        await cubit.save();
      },
      verify: (_) => expect(capturedOpIds().toSet(), hasLength(2)),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a lost answer keeps the draft and says why',
      build: () {
        answerCreate(() async => throw offline);

        return buildCubit();
      },
      act: (cubit) async {
        cubit.addItem(readingActs);
        await cubit.save();
      },
      verify: (cubit) => expect(
        cubit.state,
        isA<GroupRuleEditorSaveFailed>()
            .having((s) => s.error, 'error', offline)
            .having((s) => s.items, 'items', hasLength(1)),
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a draft with no item never reaches the Core',
      build: buildCubit,
      act: (cubit) => cubit.save(),
      verify: (_) => verifyZeroInteractions(supervisionApi),
    );
  });

  group('GroupRuleEditorCubit, editing a rule', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'opens with its latest version, from the day that version starts',
      build: () => buildCubit(rule: datedRule),
      verify: (cubit) {
        expect(cubit.state.items, [metanoia]);
        expect(
          (cubit.state.startsOn, cubit.state.endsOn),
          (
            const CairoDay(year: 2026, month: 12, day: 20),
            const CairoDay(year: 2026, month: 12, day: 31),
          ),
        );
      },
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'saves a new version of the same rule from the chosen day, keeping '
      'its kind and its last day',
      build: () {
        answerEdit();

        return buildCubit(rule: datedRule);
      },
      act: (cubit) async {
        cubit.chooseStart(today);
        await cubit.save();
      },
      verify: (_) =>
          expect(capturedEdit(), (today.wire, const KeepEndsOn(), null)),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'opens with the kind of the version it opens',
      build: () => buildCubit(
        rule: GroupRule(
          id: datedRule.id,
          cohortId: datedRule.cohortId,
          cohortName: datedRule.cohortName,
          audiences: datedRule.audiences,
          mode: GroupRuleMode.add,
          startsOn: datedRule.startsOn,
          canEdit: true,
          reaches: datedRule.reaches,
          current: datedRule.current,
          next: GroupRuleVersion(
            effectiveDate: '2026-12-20',
            weekdays: datedRule.next?.weekdays ?? const [],
            mode: GroupRuleMode.replace,
          ),
        ),
      ),
      verify: (cubit) => expect(cubit.state.mode, GroupRuleMode.replace),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'sends the new kind when he changes it',
      build: () {
        answerEdit();

        return buildCubit(rule: datedRule);
      },
      act: (cubit) async {
        cubit.chooseMode(GroupRuleMode.replace);
        await cubit.save();
      },
      verify: (_) => expect(capturedEdit().$3, GroupRuleMode.replace),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'changing the kind keeps the items of the version',
      build: () => buildCubit(rule: datedRule),
      act: (cubit) => cubit.chooseMode(GroupRuleMode.replace),
      verify: (cubit) => expect(cubit.state.items, [metanoia]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'making a dated rule open clears its last day',
      build: () {
        answerEdit();

        return buildCubit(rule: datedRule);
      },
      act: (cubit) async {
        cubit.chooseEnd(null);
        await cubit.save();
      },
      verify: (_) => expect(capturedEdit().$2, const ClearEndsOn()),
    );
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an edit that keeps the kind of the version it opened sends no kind',
      build: () {
        answerEdit();

        return buildCubit(
          rule: GroupRule(
            id: datedRule.id,
            cohortId: datedRule.cohortId,
            cohortName: datedRule.cohortName,
            audiences: datedRule.audiences,
            mode: GroupRuleMode.add,
            startsOn: datedRule.startsOn,
            canEdit: true,
            reaches: datedRule.reaches,
            current: GroupRuleVersion(
              effectiveDate: datedRule.current.effectiveDate,
              weekdays: datedRule.current.weekdays,
              mode: GroupRuleMode.replace,
            ),
          ),
        );
      },
      act: (cubit) => cubit.save(),
      verify: (_) => expect(capturedEdit().$3, isNull),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an edit sends a reading it already had back with its own first day',
      build: () {
        answerEdit();
        final reading = readingActs
            .toRuleItem(newKeyHex: () => '0000abcd')
            .withReadingStart(datedRule.startsOn);

        return buildCubit(
          rule: GroupRule(
            id: datedRule.id,
            cohortId: datedRule.cohortId,
            cohortName: datedRule.cohortName,
            audiences: datedRule.audiences,
            mode: GroupRuleMode.add,
            startsOn: datedRule.startsOn,
            canEdit: true,
            reaches: datedRule.reaches,
            current: GroupRuleVersion(
              effectiveDate: datedRule.startsOn,
              weekdays: [
                RuleWeekday(weekday: 0, items: [reading]),
              ],
            ),
          ),
        );
      },
      act: (cubit) => cubit.save(),
      verify: (_) {
        final weekdays =
            verify(
                  () => supervisionApi.editCohortRule(
                    cohortId: classCohort.id,
                    ruleId: datedRule.id,
                    opId: any(named: 'opId'),
                    effectiveDate: today.wire,
                    weekdays: captureAny(named: 'weekdays'),
                    endsOn: any(named: 'endsOn'),
                    mode: any(named: 'mode'),
                  ),
                ).captured.single
                as List<RuleWeekday>;

        expect(
          weekdays
              .expand((day) => day.items)
              .map((item) => item.reading?.startDate),
          everyElement(datedRule.startsOn),
        );
      },
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an edit of a rule that starts later cannot start before it',
      build: () => buildCubit(
        rule: GroupRule(
          id: datedRule.id,
          cohortId: datedRule.cohortId,
          cohortName: datedRule.cohortName,
          audiences: datedRule.audiences,
          mode: GroupRuleMode.add,
          startsOn: '2026-12-20',
          canEdit: true,
          reaches: 0,
          current: const GroupRuleVersion(
            effectiveDate: '2026-12-20',
            weekdays: [
              RuleWeekday(weekday: 0, items: [prime]),
            ],
          ),
        ),
      ),
      act: (cubit) => cubit.chooseStart(today),
      verify: (cubit) => expect(
        cubit.state.startsOn,
        const CairoDay(year: 2026, month: 12, day: 20),
      ),
    );
  });
}
