import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/ends_on_change.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

/// Saving «قانون جديد»: what reaches the Core, and the op_id kept across
/// retries.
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
  const offline = CoreNetworkException(message: 'offline');

  late MockCoreGroupRulesApi groupRulesApi;

  GroupRuleEditorCubit buildCubit({GroupRule? rule}) => withClock(
    noon,
    () => GroupRuleEditorCubit(
      cohort: classCohort,
      rule: rule,
      offered: const [],
      groupRulesApi: groupRulesApi,
    ),
  );

  void answerCreate(Future<GroupRule> Function() answer) => when(
    () => groupRulesApi.createCohortRule(
      cohortId: any(named: 'cohortId'),
      opId: any(named: 'opId'),
      audiences: any(named: 'audiences'),
      mode: any(named: 'mode'),
      startsOn: any(named: 'startsOn'),
      weekdays: any(named: 'weekdays'),
      endsOn: any(named: 'endsOn'),
    ),
  ).thenAnswer((_) => answer());

  List<Object?> capturedOpIds() => verify(
    () => groupRulesApi.createCohortRule(
      cohortId: any(named: 'cohortId'),
      opId: captureAny(named: 'opId'),
      audiences: any(named: 'audiences'),
      mode: any(named: 'mode'),
      startsOn: any(named: 'startsOn'),
      weekdays: any(named: 'weekdays'),
      endsOn: any(named: 'endsOn'),
    ),
  ).captured;

  setUpAll(() {
    registerFallbackValue(GroupRuleMode.add);
    registerFallbackValue(const KeepEndsOn());
  });

  setUp(() => groupRulesApi = MockCoreGroupRulesApi());

  group('GroupRuleEditorCubit, saving a new rule', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'sends the class, its audience, its kind, its dates and a reading '
      'starting on the first day',
      build: () {
        answerCreate(() async => savedRule);

        return buildCubit();
      },
      act: (cubit) => withClock(noon, () async {
        cubit
          ..addItem(readingActs)
          ..chooseStart(today.plusDays(1))
          ..chooseEnd(today.plusDays(30));
        await cubit.save();
      }),
      verify: (cubit) {
        final reading = cubit.state.draft.listedItems.single;
        verify(
          () => groupRulesApi.createCohortRule(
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
      act: (cubit) => withClock(noon, () async {
        cubit.addItem(readingActs);
        await cubit.save();
        cubit.chooseStart(today.plusDays(1));
        await cubit.save();
      }),
      verify: (_) => expect(capturedOpIds().toSet(), hasLength(2)),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'the first draft sent again after another was refused keeps its op_id',
      build: () {
        final answers = <Future<GroupRule> Function()>[
          () async => throw offline,
          () async => throw const CoreForbiddenException(message: 'no'),
          () async => savedRule,
        ];
        answerCreate(() => answers.removeAt(0)());

        return buildCubit();
      },
      act: (cubit) => withClock(noon, () async {
        cubit.addItem(readingActs);
        await cubit.save();
        cubit.chooseEnd(today.plusDays(3));
        await cubit.save();
        cubit.chooseEnd(null);
        await cubit.save();
      }),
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
            .having((s) => s.saveError, 'error', offline)
            .having((s) => s.draft.listedItems, 'items', hasLength(1)),
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a draft with no item never reaches the Core',
      build: buildCubit,
      act: (cubit) => cubit.save(),
      verify: (_) => verifyZeroInteractions(groupRulesApi),
    );
  });
}
