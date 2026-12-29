import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_and_part.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_update_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

/// A [ServantMemberCubit] over a mock Core, and the page its tests start on.
class MemberCubitHarness {
  static const summary = PersonSummary(
    personRef: 'person-1',
    linked: true,
    needsEncouragement: false,
    level: 2,
    part: 1,
    streak: 5,
  );
  static const loaded = ServantMemberLoaded(
    summary: summary,
    lastSevenDays: [],
    medals: MedalCollection(earned: [], locked: []),
  );
  static const newRule = RuleView(
    source: RuleSource.personal,
    setByKind: 'servant',
    weekdays: [],
    offeredItems: [],
  );
  static const choice = LevelAndPart(level: 3, part: 2);
  static const saved = LevelUpdateResult(
    level: 3,
    part: 2,
    levelSince: '2026-12-22',
    completeDays: 0,
    daysNeeded: 120,
  );
  static const forbidden = CoreForbiddenException(message: 'No set_rule');
  static const offline = CoreNetworkException(message: 'offline');

  final MockCoreSupervisionApi supervisionApi = MockCoreSupervisionApi();
  FakeFeatureFlagsRepo flags = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
    enableSpiritualNotebookGroupRules: true,
  );

  /// Holds back a write until a test answers it.
  final Completer<LevelUpdateResult> answer = Completer<LevelUpdateResult>();
  final List<String> opIds = [];

  static const cohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  static const ruleSetter = CoreUserRole(
    isPriest: true,
    churchWide: {CoreServantPermission.setRule},
    byCohortRef: {},
  );

  ServantMemberCubit build() => ServantMemberCubit(
    cohort: cohort,
    readRole: () => ruleSetter,
    supervisionApi: supervisionApi,
    featureFlags: flags,
  );

  void answerLevel(Future<LevelUpdateResult> Function() reply) =>
      when(
        () => supervisionApi.setPersonLevel(
          personRef: 'person-1',
          opId: any(named: 'opId'),
          level: any(named: 'level'),
          part: any(named: 'part'),
        ),
      ).thenAnswer((invocation) {
        opIds.add(invocation.namedArguments[#opId] as String);

        return reply();
      });

  void answerEncouragement(Future<EncouragementResult> Function() reply) =>
      when(
        () => supervisionApi.encourage(
          cohortId: 'cohort-1',
          opId: any(named: 'opId'),
          personRefs: ['person-1'],
        ),
      ).thenAnswer((_) => reply());

  Future<void> encourage(ServantMemberCubit cubit) =>
      cubit.sendEncouragement(cohortId: 'cohort-1', personRef: 'person-1');

  /// The page reads as [loaded] does, with [streak] days in a row and, once
  /// one is saved, [level].
  void answerPage({int streak = 8, Future<void>? after, LevelAndPart? level}) {
    when(() => supervisionApi.getPersonSummary('person-1')).thenAnswer((
      _,
    ) async {
      await after;

      return summary.copyWith(
        streak: streak,
        level: level?.level ?? summary.level,
        part: level?.part ?? summary.part,
      );
    });
    when(
      () => supervisionApi.getPersonDayRange(
        'person-1',
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => const []);
    when(
      () => supervisionApi.getPersonMedals('person-1'),
    ).thenAnswer((_) async => loaded.medals);
    when(
      () => supervisionApi.getPersonRule('person-1'),
    ).thenAnswer((_) async => newRule);
  }

  ({int? level, int? part, int? streak}) shownOn(ServantMemberState state) {
    final page = state as ServantMemberLoaded;

    return (
      level: page.summary.level,
      part: page.summary.part,
      streak: page.summary.streak,
    );
  }

  ({bool encouragementSent, bool canSetLevel}) marksOn(
    ServantMemberState state,
  ) {
    final page = state as ServantMemberLoaded;

    return (
      encouragementSent: page.encouragementSent,
      canSetLevel: page.canSetLevel,
    );
  }
}
