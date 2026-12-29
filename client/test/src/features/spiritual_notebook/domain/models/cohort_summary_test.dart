import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const nobody = CohortMemberSummary(
    personRef: '',
    linked: false,
    markedToday: false,
    completeDaysLast7: 0,
    streak: 0,
    level: 1,
    part: 1,
    needsEncouragement: false,
    treeThirstState: TreeThirstState.none,
  );

  group('CohortSummary', () {
    test('reads the class and every member the Core answers', () {
      final summary = CohortSummary.fromJson(const {
        'cohort_id': 'cohort-1',
        'day': '2026-12-08',
        'items': [
          {
            'person_ref': '5512',
            'linked': true,
            'marked_today': true,
            'complete_days_7d': 3,
            'streak': 2,
            'level': 2,
            'part': 3,
            'needs_encouragement': true,
            'tree_thirst_state': 'wilting',
            'last_communion': '2026-12-06',
          },
        ],
      });

      expect(
        summary,
        const CohortSummary(
          cohortId: 'cohort-1',
          day: '2026-12-08',
          items: [
            CohortMemberSummary(
              personRef: '5512',
              linked: true,
              markedToday: true,
              completeDaysLast7: 3,
              streak: 2,
              level: 2,
              part: 3,
              needsEncouragement: true,
              treeThirstState: TreeThirstState.wilting,
              lastCommunion: '2026-12-06',
            ),
          ],
        ),
      );
    });

    test('a class the Core answers with no fields has no one, and members '
        'that are not objects are skipped', () {
      expect(
        CohortSummary.fromJson(const {}),
        const CohortSummary(cohortId: '', day: '', items: []),
      );
      expect(
        CohortSummary.fromJson(const {
          'items': ['5512', <String, dynamic>{}],
        }).items,
        const [nobody],
      );
      expect(CohortSummary.fromJson(const {'items': '5512'}).items, isEmpty);
    });

    test('a member with a thirst this version does not know has no tree '
        'to water', () {
      expect(
        CohortMemberSummary.fromJson(const {'tree_thirst_state': 'frozen'}),
        nobody,
      );
    });
  });
}
