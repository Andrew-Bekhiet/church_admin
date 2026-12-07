import 'package:church_admin/church_admin.dart';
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
  });
}

abstract final class _CohortFixtures {
  static CohortMemberSummary member(
    String personRef, {
    bool linked = true,
    bool needsEncouragement = false,
    TreeThirstState thirst = TreeThirstState.watered,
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
