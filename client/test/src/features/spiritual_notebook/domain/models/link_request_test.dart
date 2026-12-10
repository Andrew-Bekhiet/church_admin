import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LinkRequest', () {
    test('a profile written from the class link and already approved joined '
        'by the link', () {
      final request = LinkRequest.fromJson(
        jsonDecode('''
          { "id": "01a236fd-3e46-7a4a-8d33-235345801b80", "state": "approved",
            "tier": "weak", "twin": false, "source": "written",
            "typed": { "name": "بيتر مينا عادل", "birth_date": "2011-04-02" },
            "held": [], "created_at": "2026-12-07T18:02:11.120Z",
            "written": { "gender": "male", "study_year": 10,
                         "phone": "+201015555666", "father_phone": null,
                         "mother_phone": "+201015555777", "cohort_id": "c-1" } }
          ''') as Map<String, dynamic>,
      );

      expect(request.joinedByLink, isTrue);
    });

    test('a written profile still provisional did not join by the link', () {
      final request = LinkRequest.fromJson(const {
        'id': 'link-1',
        'state': 'provisional',
        'tier': 'high',
        'source': 'written',
      });

      expect(request.joinedByLink, isFalse);
    });

    test('an approved join from typed data did not join by the link', () {
      final request = LinkRequest.fromJson(const {
        'id': 'link-1',
        'state': 'approved',
        'source': 'join',
      });

      expect(request.joinedByLink, isFalse);
    });

    test('a join from the class link that continued a person Church Admin '
        'holds is in the class data', () {
      const request = LinkRequest(
        id: 'link-1',
        state: LinkRequestState.approved,
        tier: LinkRequestTier.high,
        twin: false,
        source: LinkRequestSource.written,
        typedName: 'بيتر مينا عادل',
        held: [LinkRequestCandidate(personRef: '5512', name: 'بيتر مينا عادل')],
      );

      expect(request.joinedAsChurchAdminPerson, isTrue);
    });

    test('a join from the class link the Core made a new profile for is not '
        'in the class data', () {
      const request = LinkRequest(
        id: 'link-1',
        state: LinkRequestState.approved,
        tier: LinkRequestTier.weak,
        twin: false,
        source: LinkRequestSource.written,
        typedName: 'بيتر مينا عادل',
        held: [
          LinkRequestCandidate(
            personRef: '${ResolvedPersonInfo.corePersonPrefix}0f1e',
            name: 'بيتر مينا عادل',
          ),
        ],
      );

      expect(request.joinedAsChurchAdminPerson, isFalse);
    });
  });
}
