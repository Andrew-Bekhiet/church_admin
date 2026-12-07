import 'dart:convert';

import 'package:church_admin/church_admin.dart';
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
