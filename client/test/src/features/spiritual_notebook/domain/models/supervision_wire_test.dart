import 'dart:convert';

import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_data.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_tier.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_written.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/phone_match.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pins the supervision wire shapes to the Core's recorded answers.
void main() {
  group('Core supervision answers', () {
    test('a link request reads its match, the held person and what was '
        'written', () {
      final request = LinkRequest.fromJson(
        jsonDecode('''
          { "id": "01a236fd-3e46-7a4a-8d33-235345801b73", "state": "provisional",
            "tier": "high", "twin": true, "source": "written",
            "typed": { "name": "مينا عادل فهيم", "birth_date": "2015-03-14" },
            "held": [ { "person_ref": null, "name": "مينا عادل فهيم",
                        "birth_date": "2015-03-14", "phone_matches": "father" } ],
            "created_at": "2026-12-02T13:41:35.942Z",
            "written": { "gender": "female", "study_year": 8,
                         "phone": "+201012345678", "father_phone": "+201112223344",
                         "mother_phone": null, "cohort_id": "c-1" } }
          ''') as Map<String, dynamic>,
      );

      expect(request.state, LinkRequestState.provisional);
      expect(request.tier, LinkRequestTier.high);
      expect(request.twin, isTrue);
      expect(request.source, LinkRequestSource.written);
      expect(request.held.single.personRef, isNull);
      expect(request.held.single.phoneMatches, PhoneMatch.father);
      expect(
        request.written,
        const LinkRequestWritten(
          gender: 'female',
          studyYear: 8,
          phone: '+201012345678',
          fatherPhone: '+201112223344',
        ),
      );
    });

    test('an edit request reads its fields by name, the numbers the Core '
        'does not keep as null', () {
      final request = EditRequest.fromJson(
        jsonDecode('''
          { "id": "01a236fd-4005-74be-b342-8d43e595da98", "person_ref": "5512",
            "display_name": "مينا عادل فهيم", "state": "pending",
            "changes": { "study_year": 5, "father_phone": "+201112345678" },
            "current": { "name": "مينا عادل فهيم", "gender": "male",
                         "birth_date": "2015-03-14", "study_year": 4,
                         "father_phone": null, "mother_phone": null },
            "note": "نجحت وطلعت خامسة", "applied_in": null, "reason": null,
            "created_at": "2026-12-02T13:41:36.389Z" }
          ''') as Map<String, dynamic>,
      );

      expect(request.changes, {
        EditRequestField.studyYear: 5,
        EditRequestField.fatherPhone: '+201112345678',
      });
      expect(request.current[EditRequestField.gender], 'male');
      expect(request.current[EditRequestField.fatherPhone], isNull);
    });

    test("a person's summary reads his progress and the flat tree", () {
      final summary = PersonSummary.fromJson(
        jsonDecode('''
          { "person_ref": "5512", "linked": true, "stage": "primary", "level": 1,
            "part": 2, "streak": 9, "longest_streak": 21,
            "tree": { "stage": 3, "thirsty": false, "thirst_state": "watered",
                      "thirst_level": 1 },
            "complete_days_7d": 5, "complete_days_30d": 19, "medals": 2,
            "last_confession": "2026-10-30", "last_communion": "2026-11-22",
            "needs_encouragement": false,
            "contact": { "birth_date": "2015-03-14", "phone": null,
                         "father_phone": null, "mother_phone": null } }
          ''') as Map<String, dynamic>,
      );

      expect(summary.completeDaysLast7, 5);
      expect(summary.recentMonthCompleteDays, 19);
      expect(summary.tree?.thirst.state, TreeThirstState.watered);
      expect(summary.contact?.birthDate, '2015-03-14');
    });

    test('a class summary reads each member, a core: person included', () {
      final summary = CohortSummary.fromJson(
        jsonDecode('''
          { "cohort_id": "0193b1c2-80ca-7d35-8b9e-5ad84d826209", "day": "2026-12-01",
            "items": [
              { "person_ref": "5520", "linked": true, "marked_today": false,
                "complete_days_7d": 1, "streak": 0, "level": 1, "part": 1,
                "needs_encouragement": true, "tree_thirst_state": "last_day",
                "last_communion": null },
              { "person_ref": "core:0193b1c2-9a41-7e22-b310-4c5d6e7f8091",
                "linked": true, "marked_today": true, "complete_days_7d": 3,
                "streak": 2, "level": 1, "part": 1, "needs_encouragement": false,
                "tree_thirst_state": "watered", "last_communion": null } ] }
          ''') as Map<String, dynamic>,
      );

      expect(summary.items.first.completeDaysLast7, 1);
      expect(summary.items.first.treeThirstState, TreeThirstState.lastDay);
      expect(summary.items.last.isCoreOnlyPerson, isTrue);
    });

    test('a points board reads its period, years and rows', () {
      final board = LeaderboardData.fromJson(
        jsonDecode('''
          { "study_year": 4, "period": "month", "from": "2026-11-01",
            "to": "2026-12-01", "study_years": [3, 4, 8],
            "rules": { "mark": 1, "complete_day": 2, "finished_book": 10 },
            "items": [ { "rank": 1, "name": "مينا عادل", "points": 74, "me": false,
                         "parts": { "items_done": 40, "items_points": 40,
                                    "complete_days": 12, "complete_days_points": 24,
                                    "books": 1, "books_points": 10 },
                         "person_ref": "5512" } ] }
          ''') as Map<String, dynamic>,
      );

      expect(board.period, LeaderboardPeriod.month);
      expect(board.studyYears, [3, 4, 8]);
      expect(board.items.single.personRef, '5512');
    });

    test("a member's day reads a free item's title, a reading's chapters, "
        'where each comes from and a raised target', () {
      final day = DayView.fromJson(
        jsonDecode('''
          { "day": "2026-12-13", "editable": false, "complete": false,
            "items": [
              { "key": "c_0a1b2c3d", "type": "check", "target": 1, "value": 1,
                "core": false, "title": "زيارة مريض",
                "source": { "kind": "cohort", "cohort_id": "cohort-1",
                            "cohort_name": "رابعة", "rule_id": "rule-1" } },
              { "key": "r_0000abcd", "type": "count", "target": 1, "value": 0,
                "core": false,
                "reading": { "book": "ACT", "book_name": "أعمال الرسل",
                             "from_chapter": 3, "to_chapter": 3 } },
              { "key": "bible", "type": "count", "target": 9, "value": 4,
                "core": true, "source": { "kind": "personal" },
                "own_target": 3,
                "raised_by": { "kind": "cohort", "cohort_id": "cohort-1",
                               "cohort_name": "رابعة", "rule_id": "rule-1" } } ] }
          ''') as Map<String, dynamic>,
      );
      const classRule = ItemSource(
        kind: RuleSource.cohort,
        cohortId: 'cohort-1',
        cohortName: 'رابعة',
        ruleId: 'rule-1',
      );

      expect(
        [
          for (final item in day.items)
            (
              item.title,
              item.reading,
              item.source,
              item.ownTarget,
              item.raisedBy,
            ),
        ],
        [
          ('زيارة مريض', null, classRule, null, null),
          (
            null,
            const ReadingSpec(
              book: 'ACT',
              bookName: 'أعمال الرسل',
              fromChapter: 3,
              toChapter: 3,
            ),
            null,
            null,
            null,
          ),
          (
            null,
            null,
            const ItemSource(kind: RuleSource.personal),
            3,
            classRule,
          ),
        ],
      );
    });

    test("a member's rule reads who set it", () {
      final rule = RuleView.fromJson(
        jsonDecode('''
          { "source": "personal",
            "set_by": { "kind": "account", "name": "بيشوي سمير حنا" },
            "effective_date": "2026-12-02",
            "weekdays": [ { "weekday": 0, "items": [ { "key": "bible",
              "type": "count", "target": 3, "core": true } ] } ],
            "offered_items": [], "upcoming": null }
          ''') as Map<String, dynamic>,
      );

      expect(rule.source, RuleSource.personal);
      expect(rule.setByName, 'بيشوي سمير حنا');
      expect(rule.weekdays.single.items.single.isCheck, isFalse);
    });
  });
}
