import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/ends_on_change.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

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
  const metanoia = RuleItem(
    key: 'metanoia',
    type: CoreItemType.count,
    target: 5,
    core: false,
  );
  const praying = NewCustomItem(
    title: 'صلاة للفصل',
    type: CoreItemType.count,
    target: 3,
  );
  const source = {'kind': 'cohort', 'cohort_id': 'cohort-1'};
  final rule = GroupRule.fromJson({
    'id': 'rule-1',
    'cohort_id': 'cohort-1',
    'cohort_name': 'فصل رابعة',
    'audiences': ['members'],
    'mode': 'add',
    'starts_on': '2026-12-01',
    'can_edit': true,
    'reaches': 28,
    'current': {
      'effective_date': '2026-12-01',
      'weekdays': [
        for (int day = 0; day < 7; day++)
          {
            'weekday': day,
            'items': [
              {
                'key': 'bible',
                'type': 'count',
                'target': day == 5 ? 4 : 2,
                'core': true,
                'source': source,
              },
              if (day == 1 || day == 3)
                {
                  'key': 'prayer_prime',
                  'type': 'check',
                  'target': 1,
                  'core': true,
                  'source': source,
                },
              if (day == 2 || day == 4)
                {
                  'key': 'metanoia',
                  'type': 'count',
                  'target': day == 2 ? 10 : 20,
                  'core': false,
                  'source': source,
                },
              if (day < 3)
                {
                  'key': 'c_0a1b2c3d',
                  'type': 'check',
                  'target': 1,
                  'core': false,
                  'title': 'زيارة مريض',
                  'source': source,
                },
            ],
          },
      ],
    },
  });
  const acts = BibleBook(
    code: 'ACT',
    name: 'أعمال الرسل',
    chapters: 28,
    testament: BibleTestament.newTestament,
  );

  late MockCoreGroupRulesApi groupRulesApi;
  late Completer<GroupRule> answer;

  GroupRuleEditorCubit build() => withClock(
    noon,
    () => GroupRuleEditorCubit(
      cohort: classCohort,
      offered: const [bible, prime, metanoia],
      rule: rule,
      groupRulesApi: groupRulesApi,
    ),
  );

  Future<GroupRule> edit() => groupRulesApi.editCohortRule(
    cohortId: any(named: 'cohortId'),
    ruleId: any(named: 'ruleId'),
    opId: any(named: 'opId'),
    effectiveDate: any(named: 'effectiveDate'),
    weekdays: any(named: 'weekdays'),
    endsOn: any(named: 'endsOn'),
    mode: any(named: 'mode'),
  );

  setUpAll(() {
    registerFallbackValue(GroupRuleMode.add);
    registerFallbackValue(const KeepEndsOn());
  });

  setUp(() {
    groupRulesApi = MockCoreGroupRulesApi();
    answer = Completer<GroupRule>();
  });

  group('GroupRuleEditorCubit while a save is on its way', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'no item is changed',
      build: () {
        when(edit).thenAnswer((_) => answer.future);

        return build();
      },
      act: (cubit) {
        unawaited(cubit.save());
        cubit
          ..editItem(const RemoveRuleItem(bible))
          ..addItem(praying)
          ..chooseEnd(const CairoDay(year: 2026, month: 12, day: 30));
      },
      verify: (cubit) => expect(
        [cubit.state.draft.weekdays, cubit.state.draft.endsOn],
        [rule.current.weekdays, null],
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a second save is not sent',
      build: () {
        when(edit).thenAnswer((_) => answer.future);

        return build();
      },
      act: (cubit) {
        unawaited(cubit.save());
        unawaited(cubit.save());
      },
      expect: () => contains(isA<GroupRuleEditorSaving>()),
      verify: (_) => verify(edit).called(1),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'books that arrive do not end it',
      build: () {
        when(edit).thenAnswer((_) => answer.future);
        when(
          () => groupRulesApi.getBibleBooks(),
        ).thenAnswer((_) async => const [acts]);

        return build();
      },
      act: (cubit) async {
        unawaited(cubit.save());
        await cubit.loadBooks();
      },
      verify: (cubit) => expect(
        (cubit.state.isSaving, cubit.state.bibleBooks.books),
        (true, const [acts]),
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an answer after the editor closed changes nothing',
      build: () {
        when(edit).thenAnswer((_) => answer.future);

        return build();
      },
      act: (cubit) async {
        final saving = cubit.save();
        await cubit.close();
        answer.complete(rule);
        await saving;
      },
      verify: (cubit) => expect(cubit.state, isA<GroupRuleEditorSaving>()),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a choice made after the editor closed is ignored',
      build: build,
      act: (cubit) async {
        await cubit.close();
        cubit.chooseEnd(const CairoDay(year: 2026, month: 12, day: 30));
      },
      verify: (cubit) => expect(cubit.state.draft.endsOn, isNull),
    );
  });
}
