import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_data.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_parts.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_rules.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const noParts = LeaderboardParts(
    itemsDone: 0,
    itemsPoints: 0,
    completeDays: 0,
    completeDaysPoints: 0,
    books: 0,
    booksPoints: 0,
  );

  group('LeaderboardData', () {
    test('reads every field of the points board the Core answers', () {
      final board = LeaderboardData.fromJson(const {
        'study_year': 8,
        'period': 'month',
        'from': '2026-12-01',
        'to': '2026-12-31',
        'study_years': [7, 8],
        'rules': {'mark': 2, 'complete_day': 3, 'finished_book': 20},
        'items': [
          {
            'rank': 1,
            'name': 'بيتر',
            'points': 42,
            'me': true,
            'person_ref': '5512',
            'parts': {
              'items_done': 10,
              'items_points': 20,
              'complete_days': 4,
              'complete_days_points': 12,
              'books': 1,
              'books_points': 10,
            },
          },
        ],
      });

      expect(
        board,
        const LeaderboardData(
          studyYear: 8,
          period: LeaderboardPeriod.month,
          from: '2026-12-01',
          to: '2026-12-31',
          studyYears: [7, 8],
          rules: LeaderboardRules(mark: 2, completeDay: 3, finishedBook: 20),
          items: [
            LeaderboardEntry(
              rank: 1,
              name: 'بيتر',
              points: 42,
              me: true,
              personRef: '5512',
              parts: LeaderboardParts(
                itemsDone: 10,
                itemsPoints: 20,
                completeDays: 4,
                completeDaysPoints: 12,
                books: 1,
                booksPoints: 10,
              ),
            ),
          ],
        ),
      );
    });

    test('a board the Core answers with no fields counts the year, with no '
        'rules and no one on it', () {
      expect(
        LeaderboardData.fromJson(const {}),
        const LeaderboardData(
          period: LeaderboardPeriod.year,
          studyYears: [],
          items: [],
        ),
      );
    });

    test('a period this version does not know is the year, and fields of '
        'the wrong shape read as none', () {
      final board = LeaderboardData.fromJson(const {
        'period': 'week',
        'study_years': [7, 'eight', 9],
        'rules': 'default',
        'items': [
          'بيتر',
          {'parts': 'none'},
        ],
      });

      expect(
        board,
        const LeaderboardData(
          period: LeaderboardPeriod.year,
          studyYears: [7, 9],
          items: [
            LeaderboardEntry(
              rank: 0,
              name: '',
              points: 0,
              me: false,
              parts: noParts,
            ),
          ],
        ),
      );
    });

    test("rules with no fields are the Core's own", () {
      expect(
        LeaderboardRules.fromJson(const {}),
        const LeaderboardRules(mark: 1, completeDay: 2, finishedBook: 10),
      );
    });
  });
}
