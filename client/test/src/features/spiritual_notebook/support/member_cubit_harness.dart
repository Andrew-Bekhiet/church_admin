import 'dart:async';

import 'package:church_admin/church_admin.dart';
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
  static const choice = LevelChoice(level: 3, part: 2);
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

  ServantMemberCubit build() =>
      ServantMemberCubit(supervisionApi: supervisionApi, featureFlags: flags);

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

  /// The page reads as [loaded] does, with [streak] days in a row.
  void answerPage({int streak = 8, Future<void>? after}) {
    when(() => supervisionApi.getPersonSummary('person-1')).thenAnswer((
      _,
    ) async {
      await after;

      return summary.copyWith(streak: streak);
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

  ({bool encouragementSent, bool isLevelForbidden}) marksOn(
    ServantMemberState state,
  ) {
    final page = state as ServantMemberLoaded;

    return (
      encouragementSent: page.encouragementSent,
      isLevelForbidden: page.isLevelForbidden,
    );
  }
}
