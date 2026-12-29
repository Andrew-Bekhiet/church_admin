import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ServantCohortLoaded.filteredMembers', () {
    test('«محتاجين متابعة» keeps those flagged for encouragement, watered '
        'or not', () {
      final flaggedWatered = _CohortFixtures.member(
        'flagged',
        needsEncouragement: true,
      );
      final wiltingNotFlagged = _CohortFixtures.member(
        'wilting',
        thirst: TreeThirstState.wilting,
      );

      final state = _CohortFixtures.loaded([
        flaggedWatered,
        wiltingNotFlagged,
      ], ServantCohortFilter.needsFollowUp);

      expect(state.filteredMembers, [flaggedWatered]);
    });

    test('«شجرتهم عطشانة» keeps linked members whose tree needs water, '
        'flagged or not', () {
      final flaggedWatered = _CohortFixtures.member(
        'flagged',
        needsEncouragement: true,
      );
      final wiltingNotFlagged = _CohortFixtures.member(
        'wilting',
        thirst: TreeThirstState.wilting,
      );
      final thirstyUnlinked = _CohortFixtures.member(
        'unlinked',
        linked: false,
        thirst: TreeThirstState.thirsty,
      );

      final state = _CohortFixtures.loaded([
        flaggedWatered,
        wiltingNotFlagged,
        thirstyUnlinked,
      ], ServantCohortFilter.thirsty);

      expect(state.filteredMembers, [wiltingNotFlagged]);
    });

    test('«لسه مفعّلوش» keeps the members who have not activated the app', () {
      final linked = _CohortFixtures.member('linked');
      final unlinked = _CohortFixtures.member('unlinked', linked: false);

      final state = _CohortFixtures.loaded([
        linked,
        unlinked,
      ], ServantCohortFilter.notLinked);

      expect(state.filteredMembers, [unlinked]);
    });

    test('«ما كمّلوش النهارده» keeps linked members whose today is not '
        'complete', () {
      final done = _CohortFixtures.member(
        'done',
        lastDays: _CohortFixtures.daysEndingWith(today: true),
      );
      final notDone = _CohortFixtures.member(
        'not-done',
        lastDays: _CohortFixtures.daysEndingWith(today: false),
      );
      final unlinked = _CohortFixtures.member('unlinked', linked: false);

      final state = _CohortFixtures.loaded([
        done,
        notDone,
        unlinked,
      ], ServantCohortFilter.notCompletedToday);

      expect(state.filteredMembers, [notDone]);
    });
  });

  group('ServantCohortLoaded.personOf', () {
    test('a class-link joiner shows the name he wrote', () {
      final joiner = _CohortFixtures.member(
        'core:joiner',
        displayName: 'كاترين فادي',
      );

      final person = _CohortFixtures.loaded([
        joiner,
      ], ServantCohortFilter.all).personOf(joiner);

      expect(person.displayName, joiner.displayName);
    });

    test('a class-link joiner with no name shows the placeholder', () {
      final joiner = _CohortFixtures.member('core:joiner');

      final person = _CohortFixtures.loaded([
        joiner,
      ], ServantCohortFilter.all).personOf(joiner);

      expect(person, ResolvedPersonInfo.unresolved(joiner.personRef));
    });
  });
}

abstract final class _CohortFixtures {
  /// Six complete days, then [today].
  static List<bool> daysEndingWith({required bool today}) => [
    ...List.filled(CohortMemberSummary.lastDaysCount - 1, true),
    today,
  ];

  static CohortMemberSummary member(
    String personRef, {
    bool linked = true,
    bool needsEncouragement = false,
    TreeThirstState thirst = TreeThirstState.watered,
    List<bool> lastDays = const [],
    String? displayName,
  }) => CohortMemberSummary(
    personRef: personRef,
    linked: linked,
    markedToday: false,
    completeDaysLast7: 0,
    streak: 0,
    level: 1,
    part: 1,
    needsEncouragement: needsEncouragement,
    treeThirstState: thirst,
    lastDays: lastDays,
    displayName: displayName,
  );

  static ServantCohortLoaded loaded(
    List<CohortMemberSummary> members,
    ServantCohortFilter filter,
  ) => ServantCohortLoaded(
    cohortId: 'cohort-1',
    summary: CohortSummary(
      cohortId: 'cohort-1',
      day: '2026-12-01',
      items: members,
    ),
    directory: const {},
    filter: filter,
  );
}
