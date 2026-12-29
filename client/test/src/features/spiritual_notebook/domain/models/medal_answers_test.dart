import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_category.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_condition.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Medal answers', () {
    test('medals the Core answers with no fields are of another category, '
        'with no grade, day, condition or progress', () {
      final medals = MedalCollection.fromJson(const {
        'earned': [<String, dynamic>{}],
        'locked': [<String, dynamic>{}],
      });

      expect(
        medals,
        const MedalCollection(
          earned: [
            EarnedMedal(
              key: '',
              category: MedalCategory.other,
              grade: null,
              awardedOn: null,
            ),
          ],
          locked: [
            LockedMedal(key: '', category: MedalCategory.other, grade: null),
          ],
        ),
      );
    });

    test('medals that are not objects are skipped, and lists of the wrong '
        'shape read as none', () {
      expect(
        MedalCollection.fromJson(const {
          'earned': ['streak_7'],
          'locked': 'streak_30',
        }),
        const MedalCollection(earned: [], locked: []),
      );
      expect(
        MedalCollection.fromJson(const {}),
        const MedalCollection(earned: [], locked: []),
      );
    });

    test('a condition or progress that is not an object reads as none', () {
      final locked = MedalCollection.fromJson(const {
        'locked': [
          {'key': 'level_2', 'condition': 'level', 'progress': 3},
        ],
      }).locked.single;

      expect(locked.condition, isNull);
      expect(locked.progress, isNull);
    });

    test('the category the Core leaves empty is another category', () {
      expect(
        MedalCollection.fromJson(const {
          'earned': [
            {'category': ''},
          ],
        }).earned.single.category,
        MedalCategory.other,
      );
    });

    test('a condition that is not an object is none, and one with no '
        'fields counts nothing of an unknown type', () {
      expect(MedalCondition.tryFromJson('level'), isNull);
      expect(MedalCondition.tryFromJson(null), isNull);
      expect(
        MedalCondition.tryFromJson(const <String, dynamic>{}),
        const MedalCondition(type: null, atLeast: 0),
      );
    });
  });
}
