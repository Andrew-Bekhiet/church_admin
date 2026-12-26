import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/attendance_export_fixture.dart';

void main() {
  group('what a meeting has to export', () {
    const service = AttendanceExportFixture.service;
    final fourthYear = AttendanceExportFixture.fourthYear;
    final fifthYear = AttendanceExportFixture.fifthYear;
    final serviceMeeting = Meeting(
      id: 'meeting',
      name: 'اجتماع',
      audience: MeetingAudience.personsAndServants,
      isArchived: false,
      serviceId: service.id,
    );
    const groupMeeting = Meeting(
      id: 'group-meeting',
      name: 'اجتماع المجموعة',
      audience: MeetingAudience.personsAndServants,
      isArchived: false,
      groupId: 'group',
    );
    final secondOfOctober = AttendanceExportFixture.october(2);
    final ninthOfOctober = AttendanceExportFixture.october(9);
    final sixteenthOfOctober = AttendanceExportFixture.october(16);
    final everyone = AttendanceExportOptions(
      period: AttendanceExportFixture.daysOfOctober(1, 31),
      audience: MeetingAudience.personsAndServants,
    );
    final everyPerson = everyone.copyWith(
      audience: MeetingAudience.onlyPersons,
    );
    final churchWideExporter = AttendanceExportFixture.userWith(
      permissions: {UserPermission.exportAllAttendance},
    );
    final exporterOfFourthYear = AttendanceExportFixture.userWith(
      adminOn: [
        AdminOnData(
          permissionId: 'p',
          service: service,
          serviceStudyYearData: fourthYear,
          serviceAllowExportAttendance: true,
        ),
      ],
    );

    ExportableAttendance exportableIn(
      Meeting meeting, {
      required User exporter,
      required List<MeetingDayDemographicCounts> attendance,
      required List<MeetingRosterEntry>? roster,
    }) => ExportableAttendance(
      meeting: meeting,
      attendance: AttendanceExportFixture.attendanceOf(meeting, attendance),
      roster: roster,
      rights: AttendanceExportRights.resolve(user: exporter, meeting: meeting),
    );

    test('is the held days of the period up to its last day, with the persons '
        'and servants on the roster', () {
      final exportable = exportableIn(
        serviceMeeting,
        exporter: churchWideExporter,
        attendance: [
          AttendanceExportFixture.personsOn(secondOfOctober),
          AttendanceExportFixture.personsOn(ninthOfOctober),
          AttendanceExportFixture.personsOn(sixteenthOfOctober),
        ],
        roster: [
          AttendanceExportFixture.person('mina', studyYear: fifthYear),
          AttendanceExportFixture.person('mariam', studyYear: fourthYear),
          AttendanceExportFixture.servant('kyrillos'),
        ],
      );

      expect(exportable.studyYears, [fourthYear, fifthYear]);
      expect(
        exportable.forecastFor(
          everyone.copyWith(
            period: AttendanceExportFixture.daysOfOctober(3, 16),
          ),
        ),
        const AttendanceExportCounted(
          heldDaysCount: 2,
          rosterPersonsCount: 2,
          rosterServantsCount: 1,
        ),
      );
    });

    test('leaves out the persons the servant may not export and their study '
        'year', () {
      final exportable = exportableIn(
        serviceMeeting,
        exporter: exporterOfFourthYear,
        attendance: [
          AttendanceExportFixture.personsOn(
            secondOfOctober,
            studyYear: fifthYear,
          ),
        ],
        roster: [
          AttendanceExportFixture.person('mina', studyYear: fifthYear),
          AttendanceExportFixture.person('mariam', studyYear: fourthYear),
        ],
      );

      expect(exportable.studyYears, [fourthYear]);
      expect(
        exportable.forecastFor(everyPerson),
        const AttendanceExportCounted(heldDaysCount: 1, rosterPersonsCount: 1),
      );
    });

    test('is nothing in a period without a held day', () {
      final exportable = exportableIn(
        serviceMeeting,
        exporter: churchWideExporter,
        attendance: [
          AttendanceExportFixture.personsOn(DateTime(2026, 9, 25)),
        ],
        roster: [AttendanceExportFixture.person('mina')],
      );

      expect(
        exportable.forecastFor(everyone),
        const AttendanceExportWithoutDays(),
      );
    });

    final personsByMeeting = <Meeting, AttendanceExportCounted>{
      serviceMeeting: const AttendanceExportCounted(
        heldDaysCount: 1,
        rosterPersonsCount: 1,
        hasUncountedServants: true,
      ),
      groupMeeting: const AttendanceExportCounted(
        heldDaysCount: 1,
        rosterPersonsCount: 1,
        rosterServantsCount: 2,
      ),
    };
    for (final MapEntry(key: meeting, value: forecast)
        in personsByMeeting.entries) {
      final (container, servants) = meeting.groupId == null
          ? ('service', 'cannot count its servants')
          : ('group', 'still counts all its servants');

      test('with a study year and gender chosen in a $container $servants', () {
        final exportable = exportableIn(
          meeting,
          exporter: churchWideExporter,
          attendance: [AttendanceExportFixture.personsOn(secondOfOctober)],
          roster: [
            AttendanceExportFixture.person('mina', studyYear: fourthYear),
            AttendanceExportFixture.person(
              'mariam',
              studyYear: fourthYear,
              gender: Gender.female,
            ),
            AttendanceExportFixture.person('fady', studyYear: fifthYear),
            AttendanceExportFixture.servant('kyrillos'),
            AttendanceExportFixture.servant('marina'),
          ],
        );

        expect(
          exportable.forecastFor(
            everyone.copyWith(
              studyYears: {fourthYear.order},
              gender: Gender.female,
            ),
          ),
          forecast,
        );
      });
    }

    group('when whoever attended has left the roster', () {
      ExportableAttendance exportable({required User exporter}) => exportableIn(
        serviceMeeting,
        exporter: exporter,
        attendance: [
          AttendanceExportFixture.personsOn(
            secondOfOctober,
            studyYear: fifthYear,
            gender: Gender.female,
          ),
          AttendanceExportFixture.personsOn(
            ninthOfOctober,
            studyYear: fourthYear,
            gender: Gender.male,
          ),
        ],
        roster: const [],
      );

      test('offers their study years', () {
        expect(
          exportable(exporter: churchWideExporter).studyYears,
          [fourthYear, fifthYear],
        );
      });

      test('can still be exported', () {
        final forecast = exportable(
          exporter: churchWideExporter,
        ).forecastFor(everyPerson.copyWith(studyYears: {fifthYear.order}));

        expect(
          forecast,
          const AttendanceExportCounted(
            heldDaysCount: 2,
            rosterPersonsCount: 0,
            hasOnlyFormerPersons: true,
          ),
        );
      });

      final optionsMatchingNobody = {
        'gender': everyPerson.copyWith(
          studyYears: {fifthYear.order},
          gender: Gender.male,
        ),
        'day': everyPerson.copyWith(
          studyYears: {fifthYear.order},
          period: AttendanceExportFixture.daysOfOctober(9, 9),
        ),
      };
      for (final MapEntry(key: choice, value: options)
          in optionsMatchingNobody.entries) {
        test('is empty for a $choice none of them attended with', () {
          expect(
            exportable(exporter: churchWideExporter).forecastFor(options),
            const AttendanceExportWithoutPeople(isFiltered: true),
          );
        });
      }

      test('is empty for a servant who may not export any of them', () {
        expect(
          exportable(exporter: exporterOfFourthYear).forecastFor(
            everyPerson.copyWith(
              period: AttendanceExportFixture.daysOfOctober(2, 2),
            ),
          ),
          const AttendanceExportWithoutPeople(isFiltered: false),
        );
      });
    });

    test('in an archived meeting is its days and the study years that '
        'attended', () {
      final archived = serviceMeeting.copyWith(isArchived: true);
      final exportable = exportableIn(
        archived,
        exporter: churchWideExporter,
        attendance: [
          AttendanceExportFixture.personsOn(
            secondOfOctober,
            studyYear: fourthYear,
          ),
        ],
        roster: null,
      );

      expect(exportable.studyYears, [fourthYear]);
      expect(
        exportable.forecastFor(everyone),
        const AttendanceExportCounted(heldDaysCount: 1),
      );
    });
  });
}
