import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/meetings/domain/models/auto_attendance_schedule.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/punch_window.dart';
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
  const fridayMorning = AutoAttendanceSchedule(
    weekday: DateTime.friday,
    attendanceWindow: PunchWindow(
      start: TimeOfDay(hour: 9, minute: 0),
      end: TimeOfDay(hour: 11, minute: 0),
    ),
    communionWindow: PunchWindow(
      start: TimeOfDay(hour: 7, minute: 0),
      end: TimeOfDay(hour: 8, minute: 0),
    ),
    recordsServants: true,
  );

  group('MeetingAudience', () {
    test('enum names match expected JSON string values', () {
      expect(MeetingAudience.onlyPersons.name, 'onlyPersons');
      expect(MeetingAudience.onlyServants.name, 'onlyServants');
      expect(MeetingAudience.personsAndServants.name, 'personsAndServants');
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
        'audience': 'onlyPersons',
        'isArchived': false,
      };

      final meeting = Meeting.fromJson(json);

      expect(meeting.showKodasCheckbox, isTrue);
    });

    test('parses the kodas flag', () {
      final json = {
        'id': 'meet-1',
        'name': 'Liturgy',
        'audience': 'onlyPersons',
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
        'audience': 'onlyPersons',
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
        'audience': 'onlyServants',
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

  group('Meeting.toInsertInput', () {
    test('builds insert input with all fields', () {
      final meeting = _meeting(
        name: 'New Meeting',
        audience: MeetingAudience.personsAndServants,
        color: const Color(0xFF2196F3),
        serviceId: 'svc-abc',
        serviceStudyYear: 2,
        serviceGender: Gender.female,
      );
      final input = meeting.toInsertInput();
      expect(input.name, 'New Meeting');
      expect(input.audience, 'personsAndServants');
      expect(input.isArchived, isFalse);
      expect(input.color, isNotNull);
      expect(input.serviceStudyYear, 2);
      expect(input.serviceGender, isFalse);
    });

    test('builds insert input for group meeting', () {
      final meeting = _meeting(
        name: 'Group Meeting',
        groupId: 'grp-abc',
      );
      final input = meeting.toInsertInput();
      expect(input.groupId, isNotNull);
      expect(input.serviceId, isNull);
      expect(input.color, isNull);
    });

    test('includes the whole schedule of a new meeting', () {
      final input = _meeting()
          .withAutoAttendanceSchedule(fridayMorning)
          .toInsertInput();

      expect(
        (
          input.autoAttendanceWeekday,
          input.autoAttendanceStartTime,
          input.autoAttendanceEndTime,
          input.autoCommunionStartTime,
          input.autoCommunionEndTime,
          input.autoAttendanceRecordsServants,
        ),
        (
          fridayMorning.weekday,
          fridayMorning.attendanceWindow.start,
          fridayMorning.attendanceWindow.end,
          fridayMorning.communionWindow?.start,
          fridayMorning.communionWindow?.end,
          true,
        ),
      );
    });
  });

  group('Meeting.toUpdateInput', () {
    final original = _meeting(name: 'Old Name');

    test('includes changed name', () {
      final updated = _meeting(name: 'New Name');
      final input = updated.toUpdateInput(oldMeeting: original);
      expect(input.name, 'New Name');
    });

    test('includes changed audience', () {
      final updated = _meeting(audience: MeetingAudience.personsAndServants);
      final input = updated.toUpdateInput(oldMeeting: original);
      expect(input.audience, 'personsAndServants');
    });

    test('includes changed color', () {
      final withColor = _meeting(color: const Color(0xFF2196F3));
      final input = withColor.toUpdateInput(oldMeeting: original);
      expect(input.color, isNotNull);
    });

    test('includes archived flag when changed', () {
      final updated = _meeting(isArchived: true);
      final input = updated.toUpdateInput(oldMeeting: original);
      expect(input.isArchived, isTrue);
    });

    test('includes the kodas flag when changed', () {
      final updated = _meeting(showKodasCheckbox: false);
      final input = updated.toUpdateInput(oldMeeting: original);
      expect(input.showKodasCheckbox, isFalse);
    });

    test('includes the whole schedule when one is set', () {
      final input = original
          .withAutoAttendanceSchedule(fridayMorning)
          .toUpdateInput(oldMeeting: original);

      expect(
        (
          input.autoAttendanceWeekday,
          input.autoAttendanceStartTime,
          input.autoAttendanceEndTime,
          input.autoCommunionStartTime,
          input.autoCommunionEndTime,
          input.autoAttendanceRecordsServants,
        ),
        (
          fridayMorning.weekday,
          fridayMorning.attendanceWindow.start,
          fridayMorning.attendanceWindow.end,
          fridayMorning.communionWindow?.start,
          fridayMorning.communionWindow?.end,
          true,
        ),
      );
    });

    test('clears every schedule column when the schedule is removed', () {
      final input = original.toUpdateInput(
        oldMeeting: original.withAutoAttendanceSchedule(fridayMorning),
      );

      expect(input.toJson(), {
        'autoAttendanceWeekday': null,
        'autoAttendanceStartTime': null,
        'autoAttendanceEndTime': null,
        'autoCommunionStartTime': null,
        'autoCommunionEndTime': null,
        'autoAttendanceRecordsServants': false,
      });
    });

    test('returns empty input when nothing changed', () {
      final input = original.toUpdateInput(oldMeeting: original);
      expect(input.name, isNull);
      expect(input.audience, isNull);
      expect(input.isArchived, isNull);
      expect(input.color, isNull);
      expect(input.showKodasCheckbox, isNull);
    });
  });
}
