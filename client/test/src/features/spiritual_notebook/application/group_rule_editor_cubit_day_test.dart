import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/ends_on_change.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft_problem.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

/// The day at a save, and what a save leaves behind.
void main() {
  const today = CairoDay(year: 2026, month: 12, day: 10);
  const tomorrow = CairoDay(year: 2026, month: 12, day: 11);
  const service = CoreCohort(
    id: 'service-1',
    ref: 'svc:service-1',
    name: 'ابتدائي',
    kind: CoreCohortKind.service,
    deleted: false,
    canSetRule: true,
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
  const praying = NewCustomItem(
    title: 'صلاة للفصل',
    type: CoreItemType.check,
    target: 1,
  );
  GroupRule ruleOfKind(GroupRuleMode mode) => GroupRule(
    id: 'rule-1',
    cohortId: 'service-1',
    cohortName: 'ابتدائي',
    audiences: const [GroupAudience.members],
    mode: mode,
    startsOn: '2026-12-01',
    canEdit: true,
    reaches: 28,
    current: const GroupRuleVersion(
      effectiveDate: '2026-12-01',
      weekdays: [
        RuleWeekday(weekday: 0, items: [bible]),
      ],
    ),
  );
  final savedRule = ruleOfKind(GroupRuleMode.add);
  late MockCoreGroupRulesApi groupRulesApi;
  late DateTime now;

  /// A save that the clock of the test reaches: 12:00 Cairo on the 10th.
  Future<T> onClock<T>(Future<T> Function() act) =>
      withClock(Clock(() => now), act);

  GroupRuleEditorCubit buildCubit({
    CoreCohort cohort = service,
    GroupRule? rule,
  }) => withClock(
    Clock(() => now),
    () => GroupRuleEditorCubit(
      cohort: cohort,
      rule: rule,
      offered: const [bible, prime],
      groupRulesApi: groupRulesApi,
    ),
  );

  GroupRuleEditorCubit withAnItem({GroupRule? rule}) =>
      buildCubit(rule: rule)..addItem(praying);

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

  setUpAll(() {
    registerFallbackValue(GroupRuleMode.add);
    registerFallbackValue(const KeepEndsOn());
  });

  setUp(() {
    groupRulesApi = MockCoreGroupRulesApi();
    now = DateTime.utc(2026, 12, 10, 10);
  });

  group('GroupRuleEditorCubit past midnight', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'moving the day is not a change he made',
      build: () => buildCubit(rule: savedRule),
      act: (cubit) => onClock(() async {
        now = DateTime.utc(2026, 12, 10, 22, 5);
        cubit.showWhatStopsSaving();
      }),
      verify: (cubit) => expect(
        (cubit.state.draft.startsOn, cubit.state.hasUnsavedChanges),
        (tomorrow, false),
      ),
    );

    late Object? sentFrom;

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'while the question stands, the new day is still what goes out',
      build: () {
        when(
          () => groupRulesApi.createCohortRule(
            cohortId: any(named: 'cohortId'),
            opId: any(named: 'opId'),
            audiences: any(named: 'audiences'),
            mode: any(named: 'mode'),
            startsOn: any(named: 'startsOn'),
            weekdays: any(named: 'weekdays'),
            endsOn: any(named: 'endsOn'),
          ),
        ).thenAnswer((invocation) async {
          sentFrom = invocation.namedArguments[#startsOn];

          return savedRule;
        });

        return withAnItem();
      },
      act: (cubit) => onClock(() async {
        cubit.showWhatStopsSaving();
        now = DateTime.utc(2026, 12, 10, 22, 5);
        await cubit.save();
      }),
      verify: (_) => expect(sentFrom, tomorrow.wire),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a last day that has passed is said, and nothing is sent',
      build: () => withAnItem()..chooseEnd(today),
      act: (cubit) => onClock(() async {
        now = DateTime.utc(2026, 12, 10, 22, 5);
        cubit.showWhatStopsSaving();
        await cubit.save();
      }),
      verify: (cubit) {
        expect(
          cubit.state.datesProblem,
          GroupRuleDraftProblem.endsBeforeStart,
        );
        verifyZeroInteractions(groupRulesApi);
      },
    );
  });

  group('GroupRuleEditorCubit around a save and the books', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a saved rule holds nothing unsaved and takes no edit',
      build: () {
        answerCreate(() async => savedRule);

        return withAnItem();
      },
      act: (cubit) => onClock(() async {
        await cubit.save();
        cubit.chooseEnd(tomorrow);
      }),
      verify: (cubit) => expect(
        (cubit.state.hasUnsavedChanges, cubit.state.draft.endsOn),
        (false, null),
      ),
    );

    late Completer<List<BibleBook>> books;

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'books that arrive after the save tell nothing more',
      build: () {
        answerCreate(() async => savedRule);
        books = Completer();
        when(groupRulesApi.getBibleBooks).thenAnswer((_) => books.future);

        return withAnItem();
      },
      act: (cubit) => onClock(() async {
        final loading = cubit.loadBooks();
        await cubit.save();
        books.complete(const []);
        await loading;
      }),
      skip: 2,
      expect: () => [isA<GroupRuleEditorSaved>()],
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an edit keeps the books read and the problem shown',
      build: () {
        when(groupRulesApi.getBibleBooks).thenAnswer((_) async => const []);

        return buildCubit();
      },
      act: (cubit) => onClock(() async {
        await cubit.loadBooks();
        cubit
          ..showWhatStopsSaving()
          ..chooseEnd(tomorrow);
      }),
      verify: (cubit) => expect(
        (cubit.state.bibleBooks is BibleBooksLoaded, cubit.state.showsProblem),
        (true, true),
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'books that arrive after the editor closed change nothing',
      build: () {
        when(groupRulesApi.getBibleBooks).thenAnswer((_) async => const []);

        return buildCubit();
      },
      act: (cubit) async {
        final books = cubit.loadBooks();
        await cubit.close();
        await books;
      },
      errors: () => isEmpty,
    );
  });
}
