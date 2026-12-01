import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Meeting _meeting({
  String id = 'm1',
  String name = 'Test Meeting',
  MeetingAudience audience = MeetingAudience.onlyPersons,
  bool isArchived = false,
  bool showKodasCheckbox = true,
  Color? color,
  String? serviceId,
  int? serviceStudyYear,
  Gender serviceGender = Gender.any,
  String? groupId,
}) => Meeting(
  id: id,
  name: name,
  audience: audience,
  isArchived: isArchived,
  showKodasCheckbox: showKodasCheckbox,
  color: color,
  serviceId: serviceId,
  serviceStudyYear: serviceStudyYear,
  serviceGender: serviceGender,
  groupId: groupId,
);

void main() {
  group('MeetingAudience', () {
    const wireValues = {
      MeetingAudience.onlyPersons: 'ONLY_PERSONS',
      MeetingAudience.onlyServants: 'ONLY_SERVANTS',
      MeetingAudience.personsAndServants: 'PERSONS_AND_SERVANTS',
    };

    test('audience round-trips through the upper-case GraphQL enum', () {
      for (final aud in MeetingAudience.values) {
        final json = _meeting(audience: aud).toJson();
        expect(json['audience'], wireValues[aud]);
        expect(Meeting.fromJson(json).audience, aud);
      }
    });

    test('includesPersons is true for onlyPersons and personsAndServants', () {
      expect(MeetingAudience.onlyPersons.includesPersons, isTrue);
      expect(MeetingAudience.personsAndServants.includesPersons, isTrue);
      expect(MeetingAudience.onlyServants.includesPersons, isFalse);
    });

    test(
      'includesServants is true for onlyServants and personsAndServants',
      () {
        expect(MeetingAudience.onlyServants.includesServants, isTrue);
        expect(MeetingAudience.personsAndServants.includesServants, isTrue);
        expect(MeetingAudience.onlyPersons.includesServants, isFalse);
      },
    );
  });

  group('Meeting.fromJson', () {
    test('a meeting without the kodas flag shows the kodas checkbox', () {
      final json = {
        'id': 'meet-1',
        'name': 'Sunday Meeting',
        'audience': 'ONLY_PERSONS',
        'isArchived': false,
      };

      final meeting = Meeting.fromJson(json);

      expect(meeting.showKodasCheckbox, isTrue);
    });

    test('parses the kodas flag', () {
      final json = {
        'id': 'meet-1',
        'name': 'Liturgy',
        'audience': 'ONLY_PERSONS',
        'isArchived': false,
        'showKodasCheckbox': false,
      };

      final meeting = Meeting.fromJson(json);

      expect(meeting.showKodasCheckbox, isFalse);
    });

    test('parses color from int', () {
      final json = {
        'id': 'meet-1',
        'name': 'Coloured Meeting',
        'audience': 'ONLY_PERSONS',
        'isArchived': false,
        'color': 0xFF2196F3,
      };
      final meeting = Meeting.fromJson(json);
      expect(meeting.color, const Color(0xFF2196F3));
    });

    test('parses full meeting JSON with optional fields', () {
      final json = {
        'id': 'meet-2',
        'name': 'Servants Meeting',
        'audience': 'ONLY_SERVANTS',
        'isArchived': true,
        'serviceId': 'svc-uuid',
        'serviceStudyYear': 3,
        'serviceGender': true,
        'groupId': null,
      };
      final meeting = Meeting.fromJson(json);
      expect(meeting.isArchived, isTrue);
      expect(meeting.audience, MeetingAudience.onlyServants);
      expect(meeting.serviceId, 'svc-uuid');
      expect(meeting.serviceStudyYear, 3);
      expect(meeting.serviceGender, Gender.male);
      expect(meeting.groupId, isNull);
    });
  });
}
