import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const priest = CoreUserRole(
    isPriest: true,
    churchWide: {CoreServantPermission.view, CoreServantPermission.setRule},
    byCohortRef: {},
  );
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const jesusPrayer = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 50,
    core: false,
  );
  final rule = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    offeredItems: const [prime, jesusPrayer],
    weekdays: [
      for (int day = 0; day < DateTime.daysPerWeek; day++)
        RuleWeekday(
          weekday: day,
          items: [
            prime,
            jesusPrayer.copyWith(
              target: day == 5 ? 100 : 50,
              ownTarget: day == 0 ? 30 : null,
            ),
          ],
        ),
    ],
  );
  final loaded = ServantMemberRuleLoaded(
    today: const CairoDay(year: 2026, month: 12, day: 22),
    rule: rule,
    canSetRule: true,
  );
  final noon = Clock.fixed(DateTime.utc(2026, 12, 22, 10));
  const offline = CoreNetworkException(message: 'offline');
  const forbidden = CoreForbiddenException(message: '');

  late MockCoreSupervisionApi supervisionApi;
  late MockCoreGroupRulesApi groupRulesApi;

  setUpAll(() => registerFallbackValue(<RuleWeekday>[]));

  setUp(() {
    supervisionApi = MockCoreSupervisionApi();
    groupRulesApi = MockCoreGroupRulesApi();
  });

  void answerRuleSaves(Future<RuleView> Function() answer) => when(
    () => supervisionApi.setPersonRule(
      personRef: any(named: 'personRef'),
      opId: any(named: 'opId'),
      effectiveDate: any(named: 'effectiveDate'),
      weekdays: any(named: 'weekdays'),
    ),
  ).thenAnswer((_) => answer());

  List<Object?> sent({required Symbol argument}) => verify(
    () => supervisionApi.setPersonRule(
      personRef: 'person-1',
      opId: argument == #opId ? captureAny(named: 'opId') : any(named: 'opId'),
      effectiveDate: argument == #effectiveDate
          ? captureAny(named: 'effectiveDate')
          : any(named: 'effectiveDate'),
      weekdays: argument == #weekdays
          ? captureAny(named: 'weekdays')
          : any(named: 'weekdays'),
    ),
  ).captured;

  ServantMemberRuleCubit build() => ServantMemberRuleCubit(
    personRef: 'person-1',
    cohort: classCohort,
    supervisionApi: supervisionApi,
    groupRulesApi: groupRulesApi,
    role: priest,
    featureFlags: FakeFeatureFlagsRepo(
      enableSpiritualNotebookSupervision: true,
    ),
  );

  ServantMemberRuleLoaded loadedOf(ServantMemberRuleCubit cubit) =>
      cubit.state as ServantMemberRuleLoaded;

  group('ServantMemberRuleCubit saving', () {
    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a second save while one is on its way sends nothing',
      build: () {
        answerRuleSaves(() => Completer<RuleView>().future);

        return build();
      },
      seed: () => loaded,
      act: (cubit) {
        unawaited(withClock(noon, cubit.saveRule));
        unawaited(withClock(noon, cubit.saveRule));
      },
      verify: (_) => expect(sent(argument: #opId), hasLength(1)),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'books read while a save is on its way do not open a second save',
      build: () {
        answerRuleSaves(() => Completer<RuleView>().future);
        when(groupRulesApi.getBibleBooks).thenAnswer((_) async => const []);

        return build();
      },
      seed: () => loaded,
      act: (cubit) async {
        unawaited(withClock(noon, cubit.saveRule));
        await cubit.loadBooks();
        unawaited(withClock(noon, cubit.saveRule));
      },
      verify: (cubit) => expect(
        (cubit.state is ServantMemberRuleSaving, sent(argument: #opId).length),
        (true, 1),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'an answer that comes after the screen is left changes nothing',
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        final answer = Completer<RuleView>();
        answerRuleSaves(() => answer.future);
        final saving = withClock(noon, cubit.saveRule);
        await cubit.close();
        answer.completeError(offline);
        await saving;
      },
      expect: () => [isA<ServantMemberRuleSaving>()],
      errors: () => isEmpty,
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a 403 on saving takes the draft away with the editing',
      build: () {
        answerRuleSaves(() async => throw forbidden);

        return build();
      },
      seed: () => loaded,
      act: (cubit) async {
        cubit.editItem(const RemoveRuleItem(prime));
        await withClock(noon, cubit.saveRule);
      },
      verify: (cubit) => expect(
        (loadedOf(cubit).canSetRule, loadedOf(cubit).hasUnsavedChanges),
        (false, false),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a failed save keeps the draft and says why',
      build: () {
        answerRuleSaves(() async => throw offline);

        return build();
      },
      seed: () => loaded,
      act: (cubit) async {
        cubit.editItem(const RemoveRuleItem(prime));
        await withClock(noon, cubit.saveRule);
      },
      verify: (cubit) => expect(
        (
          loadedOf(cubit).draft.itemWith(prime.key),
          loadedOf(cubit).ruleSaveError,
        ),
        (null, offline),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'books leave the failure of the rule where it is',
      build: () {
        answerRuleSaves(() async => throw offline);
        when(groupRulesApi.getBibleBooks).thenAnswer((_) async => const []);

        return build();
      },
      seed: () => loaded,
      act: (cubit) async {
        await withClock(noon, cubit.saveRule);
        await cubit.loadBooks();
      },
      verify: (cubit) => expect(loadedOf(cubit).ruleSaveError, offline),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'saving the same draft again is the same action to the Core',
      build: () {
        answerRuleSaves(() async => throw offline);

        return build();
      },
      seed: () => loaded,
      act: (cubit) async {
        await withClock(noon, cubit.saveRule);
        await withClock(noon, cubit.saveRule);
      },
      verify: (_) {
        final opIds = sent(argument: #opId);
        expect(opIds.last, opIds.first);
      },
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a draft changed after a failure is a new action to the Core',
      build: () {
        answerRuleSaves(() async => throw offline);

        return build();
      },
      seed: () => loaded,
      act: (cubit) async {
        await withClock(noon, cubit.saveRule);
        cubit.editItem(const RemoveRuleItem(prime));
        await withClock(noon, cubit.saveRule);
      },
      verify: (_) {
        final opIds = sent(argument: #opId);
        expect(opIds.last, isNot(opIds.first));
      },
    );
  });
}
