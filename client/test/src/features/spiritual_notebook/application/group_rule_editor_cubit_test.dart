import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft_problem.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:uuid/uuid.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

class MockUuid extends Mock implements Uuid {}

/// The draft of «قانون جديد»: its kind, who it is for, its dates and its
/// items on each weekday.
void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  const today = CairoDay(year: 2026, month: 12, day: 10);
  const weekdays = [0, 1, 2, 3, 4, 5, 6];
  final customKey = RegExp(r'^c_[0-9a-f]{8}$');
  final readingKey = RegExp(r'^r_[0-9a-f]{8}$');

  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const service = CoreCohort(
    id: 'service-1',
    ref: 'svc:service-1',
    name: 'ابتدائي',
    kind: CoreCohortKind.service,
    deleted: false,
    canSetRule: true,
    canSetServantsRule: true,
  );
  const servantsCohort = CoreCohort(
    id: 'servants-service-1',
    ref: 'svc:service-1:servants',
    name: 'خدام ابتدائي',
    kind: CoreCohortKind.servants,
    deleted: false,
    canSetServantsRule: true,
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
  const acts = BibleBook(
    code: 'ACT',
    name: 'أعمال الرسل',
    chapters: 28,
    testament: BibleTestament.newTestament,
  );
  const praying = NewCustomItem(
    title: 'صلاة للفصل',
    type: CoreItemType.count,
    target: 3,
  );
  const readingActs = NewReadingItem(
    book: acts,
    fromChapter: 1,
    toChapter: 28,
    chaptersPerDay: 1,
  );

  late MockCoreGroupRulesApi groupRulesApi;

  GroupRuleEditorCubit buildCubit({
    CoreCohort cohort = classCohort,
    Uuid uuid = const Uuid(),
    GroupRule? rule,
  }) => withClock(
    noon,
    () => GroupRuleEditorCubit(
      cohort: cohort,
      rule: rule,
      offered: [bible, prime],
      groupRulesApi: groupRulesApi,
      uuid: uuid,
    ),
  );

  List<List<String>> keysByDay(GroupRuleDraft draft) => [
    for (final day in draft.weekdays) [for (final item in day.items) item.key],
  ];

  setUp(() => groupRulesApi = MockCoreGroupRulesApi());

  group('GroupRuleEditorCubit, a new rule', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'starts as added items for the class members, from today, open and '
      'empty',
      build: buildCubit,
      verify: (cubit) {
        expect(
          (
            cubit.state.draft.mode,
            cubit.state.draft.startsOn,
            cubit.state.draft.endsOn,
            cubit.state.draft.listedItems.length,
          ),
          (GroupRuleMode.add, today, null, 0),
        );
        expect(cubit.state.draft.audiences, [GroupAudience.members]);
      },
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      '«قانون كامل» starts from the stage default: every program item on '
      'every day at its target',
      build: buildCubit,
      act: (cubit) => cubit.chooseMode(GroupRuleMode.replace),
      verify: (cubit) => expect(cubit.state.draft.weekdays, [
        for (final day in weekdays)
          RuleWeekday(
            weekday: day,
            items: [bible, prime],
          ),
      ]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'going back to «زوّد بنود» drops the program items but keeps a free '
      'item he added',
      build: buildCubit,
      act: (cubit) => cubit
        ..chooseMode(GroupRuleMode.replace)
        ..addItem(praying)
        ..chooseMode(GroupRuleMode.add),
      verify: (cubit) =>
          expect(cubit.state.draft.listedItems.map((item) => item.title), [
            praying.title,
          ]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a program item raised in a full rule stays, raised, in «زوّد بنود»',
      build: buildCubit,
      act: (cubit) => cubit
        ..chooseMode(GroupRuleMode.replace)
        ..editItem(SetRuleItem(bible, null, target: bible.target + 1))
        ..chooseMode(GroupRuleMode.add),
      verify: (cubit) {
        final held = cubit.state.draft.week.items.single;
        expect(
          (held.onFirstDay.key, held.commonTarget),
          (bible.key, bible.target + 1),
        );
        expect(held.days, WeekdaySet.everyDay.days);
      },
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a free item gets a c_ key of 8 lowercase hex',
      build: buildCubit,
      act: (cubit) => cubit.addItem(praying),
      verify: (cubit) =>
          expect(cubit.state.draft.listedItems.single.key, matches(customKey)),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a free item keeps its key when its target changes',
      build: buildCubit,
      act: (cubit) {
        cubit.addItem(praying);
        cubit.editItem(
          SetRuleItem(cubit.state.draft.listedItems.single, const {
            CoreWeekday.wednesday,
          }, target: 5),
        );
      },
      verify: (cubit) => expect(
        cubit.state.draft.weekdays[3].items.single,
        isA<RuleItem>()
            .having(
              (item) => item.key,
              'key',
              cubit.state.draft.listedItems.single.key,
            )
            .having((item) => item.target, 'target', 5),
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a reading gets an r_ key and is read on every day of the week',
      build: buildCubit,
      act: (cubit) => cubit.addItem(readingActs),
      verify: (cubit) => expect(keysByDay(cubit.state.draft), [
        for (final _ in weekdays) [matches(readingKey)],
      ]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a reading reads at most 10 chapters a day',
      build: buildCubit,
      act: (cubit) {
        cubit.addItem(readingActs);
        cubit.editItem(
          SetRuleItem(cubit.state.draft.listedItems.single, const {
            CoreWeekday.sunday,
          }, target: 14),
        );
      },
      verify: (cubit) => expect(
        cubit.state.draft.weekdays[0].items.single.target,
        ReadingSpec.maxChaptersPerDay,
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a counted item asks at most 1000 a day',
      build: buildCubit,
      act: (cubit) {
        cubit.addItem(praying);
        cubit.editItem(
          SetRuleItem(cubit.state.draft.listedItems.single, const {
            CoreWeekday.sunday,
          }, target: 1001),
        );
      },
      verify: (cubit) =>
          expect(cubit.state.draft.weekdays[0].items.single.target, 1000),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      '«بند من القانون» offers only the program items not in the list yet',
      build: buildCubit,
      act: (cubit) => cubit.addItem(const NewProgramItem(bible)),
      verify: (cubit) => expect(cubit.state.draft.programItemsToAdd, [prime]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'switching an item off on Friday takes it off that day only',
      build: buildCubit,
      act: (cubit) => cubit
        ..addItem(const NewProgramItem(bible))
        ..editItem(
          const SetRuleItem(bible, {
            CoreWeekday.sunday,
            CoreWeekday.monday,
            CoreWeekday.tuesday,
            CoreWeekday.wednesday,
            CoreWeekday.thursday,
            CoreWeekday.saturday,
          }),
        ),
      verify: (cubit) => expect(keysByDay(cubit.state.draft), [
        for (final day in weekdays) [if (day != 5) bible.key],
      ]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a draft with no item has nothing to save',
      build: buildCubit,
      verify: (cubit) =>
          expect(cubit.state.draft.problem, GroupRuleDraftProblem.noItems),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a last day before the first day is refused',
      build: buildCubit,
      act: (cubit) => cubit
        ..addItem(praying)
        ..chooseStart(today.plusDays(5))
        ..chooseEnd(today.plusDays(2)),
      verify: (cubit) => expect(
        cubit.state.draft.problem,
        GroupRuleDraftProblem.endsBeforeStart,
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a first day in the past is not taken',
      build: buildCubit,
      act: (cubit) => cubit.chooseStart(today.plusDays(-1)),
      verify: (cubit) => expect(cubit.state.draft.startsOn, today),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'two items that draw the same key both stay, each with its own',
      build: () {
        final uuid = MockUuid();
        final drawn = [
          'aaaaaaaa-0000-4000-8000-000000000000',
          'aaaaaaaa-0000-4000-8000-000000000000',
          'bbbbbbbb-0000-4000-8000-000000000000',
        ].iterator;
        when(uuid.v4).thenAnswer((_) {
          drawn.moveNext();

          return drawn.current;
        });

        return buildCubit(uuid: uuid);
      },
      act: (cubit) => cubit
        ..addItem(praying)
        ..addItem(praying),
      verify: (cubit) => expect(
        {for (final item in cubit.state.draft.listedItems) item.key},
        hasLength(2),
      ),
    );
  });

  group('GroupRuleEditorCubit, who it is for', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'the priest on a service may send it to the servants too',
      build: () => buildCubit(cohort: service),
      act: (cubit) => cubit.toggleAudience(GroupAudience.servants),
      verify: (cubit) => expect(cubit.state.draft.audiences, [
        GroupAudience.members,
        GroupAudience.servants,
      ]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'the last audience of a service rule cannot be taken off',
      build: () => buildCubit(cohort: service),
      act: (cubit) => cubit.toggleAudience(GroupAudience.members),
      verify: (cubit) =>
          expect(cubit.state.draft.audiences, [GroupAudience.members]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a class rule is for its members only',
      build: buildCubit,
      act: (cubit) => cubit.toggleAudience(GroupAudience.servants),
      verify: (cubit) =>
          expect(cubit.state.draft.audiences, [GroupAudience.members]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      "a servants cohort's rule is for the servants",
      build: () => buildCubit(cohort: servantsCohort),
      verify: (cubit) =>
          expect(cubit.state.draft.audiences, [GroupAudience.servants]),
    );
  });

  group('GroupRuleEditorCubit, the book list', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'offers the books the Core lists',
      build: () {
        when(
          () => groupRulesApi.getBibleBooks(),
        ).thenAnswer((_) async => const [acts]);

        return buildCubit();
      },
      act: (cubit) => cubit.loadBooks(),
      verify: (cubit) => expect(cubit.state.bibleBooks.books, [acts]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'says when the books could not be read',
      build: () {
        when(
          () => groupRulesApi.getBibleBooks(),
        ).thenThrow(const CoreNetworkException(message: 'offline'));

        return buildCubit();
      },
      act: (cubit) => cubit.loadBooks(),
      verify: (cubit) => expect(
        cubit.state.bibleBooks,
        isA<BibleBooksFailed>().having(
          (books) => books.error,
          'error',
          isA<CoreNetworkException>(),
        ),
      ),
    );
  });
}
