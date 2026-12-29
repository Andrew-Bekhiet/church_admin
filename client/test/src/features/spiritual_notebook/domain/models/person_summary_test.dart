import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_update_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_contact.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PersonSummary', () {
    test('reads every field of the person the Core answers', () {
      final person = PersonSummary.fromJson(const {
        'person_ref': '5512',
        'linked': true,
        'stage': 'prep',
        'level': 2,
        'part': 1,
        'streak': 4,
        'longest_streak': 9,
        'tree': {'stage': 3},
        'complete_days_7d': 5,
        'complete_days_30d': 20,
        'medals': 2,
        'last_confession': '2026-11-20',
        'last_communion': '2026-12-06',
        'needs_encouragement': true,
        'contact': {
          'birth_date': '2011-04-02',
          'phone': '+201015555666',
          'father_phone': '+201015555777',
          'mother_phone': '+201015555888',
        },
      });

      expect(
        person,
        PersonSummary(
          personRef: '5512',
          linked: true,
          stage: 'prep',
          level: 2,
          part: 1,
          streak: 4,
          longestStreak: 9,
          tree: TreeSnapshot.fromJson(const {'stage': 3}),
          completeDaysLast7: 5,
          recentMonthCompleteDays: 20,
          medals: 2,
          lastConfession: '2026-11-20',
          lastCommunion: '2026-12-06',
          needsEncouragement: true,
          contact: const PersonContact(
            birthDate: '2011-04-02',
            phone: '+201015555666',
            fatherPhone: '+201015555777',
            motherPhone: '+201015555888',
          ),
        ),
      );
    });

    test('a person the Core answers with no fields, or a tree and contact '
        'that are not objects, is unlinked with nothing known', () {
      const nobody = PersonSummary(
        personRef: '',
        linked: false,
        needsEncouragement: false,
      );

      expect(PersonSummary.fromJson(const {}), nobody);
      expect(
        PersonSummary.fromJson(const {'tree': 'oak', 'contact': '0100'}),
        nobody,
      );
    });
  });

  group('LevelUpdateResult', () {
    test('reads the level the Core set', () {
      expect(
        LevelUpdateResult.fromJson(const {
          'level': 3,
          'part': 2,
          'level_since': '2026-12-08',
          'complete_days': 40,
          'days_needed': 60,
        }),
        const LevelUpdateResult(
          level: 3,
          part: 2,
          levelSince: '2026-12-08',
          completeDays: 40,
          daysNeeded: 60,
        ),
      );
    });

    test('an answer with no fields is the first part of the first level', () {
      expect(
        LevelUpdateResult.fromJson(const {}),
        const LevelUpdateResult(
          level: 1,
          part: 1,
          levelSince: '',
          completeDays: 0,
          daysNeeded: 120,
        ),
      );
    });
  });

  group('EncouragementResult', () {
    test('reads who was encouraged and why the others were skipped', () {
      expect(
        EncouragementResult.fromJson(const {
          'sent': ['5512'],
          'skipped': [
            {'person_ref': '5513', 'reason': 'not_linked'},
            {'person_ref': '5514'},
            'core:1',
          ],
        }),
        const EncouragementResult(
          sent: ['5512'],
          skippedReasons: {'5513': 'not_linked'},
        ),
      );
    });

    test('lists of the wrong shape read as none', () {
      expect(
        EncouragementResult.fromJson(const {
          'sent': '5512',
          'skipped': {'5513': 'not_linked'},
        }),
        const EncouragementResult(sent: [], skippedReasons: {}),
      );
    });
  });
}
