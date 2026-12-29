import 'dart:convert';

import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_candidate.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_tier.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request_written.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/phone_match.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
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

    test('reads every field of the link request the Core answers', () {
      final request = LinkRequest.fromJson(const {
        'id': 'link-1',
        'state': 'provisional',
        'tier': 'medium',
        'twin': true,
        'source': 'sibling',
        'typed': {'name': 'بيتر مينا عادل', 'birth_date': '2011-04-02'},
        'held': [
          {
            'person_ref': '5512',
            'name': 'بيتر مينا',
            'birth_date': '2011-04-02',
            'phone_matches': 'father',
          },
        ],
        'written': {
          'gender': 'male',
          'study_year': 10,
          'phone': '+201015555666',
          'father_phone': '+201015555777',
          'mother_phone': '+201015555888',
        },
        'created_at': '2026-12-07T18:02:11Z',
      });

      expect(
        request,
        LinkRequest(
          id: 'link-1',
          state: LinkRequestState.provisional,
          tier: LinkRequestTier.medium,
          twin: true,
          source: LinkRequestSource.sibling,
          typedName: 'بيتر مينا عادل',
          typedBirthDate: '2011-04-02',
          held: const [
            LinkRequestCandidate(
              personRef: '5512',
              name: 'بيتر مينا',
              birthDate: '2011-04-02',
              phoneMatches: PhoneMatch.father,
            ),
          ],
          written: const LinkRequestWritten(
            gender: 'male',
            studyYear: 10,
            phone: '+201015555666',
            fatherPhone: '+201015555777',
            motherPhone: '+201015555888',
          ),
          createdAt: DateTime.utc(2026, 12, 7, 18, 2, 11),
        ),
      );
    });

    test('a link request with no fields, or values this version does not '
        'know, is a pending weak join with no one suggested', () {
      const nothing = LinkRequest(
        id: '',
        state: LinkRequestState.pending,
        tier: LinkRequestTier.weak,
        twin: false,
        source: LinkRequestSource.join,
        typedName: '',
        held: [],
      );

      expect(LinkRequest.fromJson(const {}), nothing);
      expect(
        LinkRequest.fromJson(const {
          'state': 'archived',
          'tier': 'perfect',
          'source': 'import',
          'typed': 'بيتر',
          'held': 'nobody',
          'written': 'male',
          'created_at': 'yesterday',
        }),
        nothing,
      );
    });

    test('suggested people that are not objects are skipped, and a phone '
        'match this version does not know is none', () {
      final request = LinkRequest.fromJson(const {
        'held': [
          '5512',
          {'phone_matches': 'uncle'},
        ],
      });

      expect(request.held, const [LinkRequestCandidate(name: '')]);
    });
  });
}
