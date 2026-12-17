import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MedalCollection', () {
    test('reads every field of the medals the Core answers', () {
      final medals = MedalCollection.fromJson(const {
        'earned': [
          {
            'key': 'streak_7',
            'category': 'streak',
            'grade': 'gold',
            'awarded_on': '2026-12-01',
          },
        ],
        'locked': [
          {
            'key': 'level_2',
            'category': 'level',
            'grade': 'silver',
            'condition': {'type': 'level', 'at_least': 2},
            'progress': {'value': 1, 'goal': 2},
          },
        ],
      });

      expect(
        medals,
        const MedalCollection(
          earned: [
            EarnedMedal(
              key: 'streak_7',
              category: 'streak',
              grade: 'gold',
              awardedOn: '2026-12-01',
            ),
          ],
          locked: [
            LockedMedal(
              key: 'level_2',
              category: 'level',
              grade: 'silver',
              conditionType: 'level',
              conditionAtLeast: 2,
              progress: MedalProgress(value: 1, goal: 2),
            ),
          ],
        ),
      );
    });

    test('medals that are not objects are skipped, and lists of the wrong '
        'shape read as none', () {
      final medals = MedalCollection.fromJson(const {
        'earned': ['streak_7', <String, dynamic>{}],
        'locked': 'level_2',
      });

      expect(medals.earned, const [
        EarnedMedal(key: '', category: '', grade: 'bronze', awardedOn: ''),
      ]);
      expect(medals.locked, isEmpty);
    });

    test('a locked medal with no fields is bronze, with no condition and no '
        'progress', () {
      expect(
        MedalCollection.fromJson(const {
          'locked': [
            {'condition': 'level', 'progress': 3},
          ],
        }).locked,
        const [LockedMedal(key: '', category: '', grade: 'bronze')],
      );
    });

    test('a progress with no fields is nothing of nothing', () {
      expect(
        MedalProgress.fromJson(const {}),
        const MedalProgress(value: 0, goal: 0),
      );
    });
  });
}
