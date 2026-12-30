import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/application/services/analytics_service.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/classes_dao.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/meetings_dao.dart';
import 'package:church_admin/src/features/data_analysis/application/meetings_analysis_cubit.dart';
import 'package:church_admin/src/features/data_analysis/application/meetings_analysis_state.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_meetings_attendance_analysis.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/single_day_roster_member.dart';
import 'package:church_admin/src/features/data_analysis/presentation/utils/attendance_breakdown_row_texts.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateTimeRange;
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_logging_service.dart';
import '../../../fakes/recording_analytics_provider.dart';

class _MockMeetingsDAO extends Mock implements MeetingsDAO {}

class _MockClassesDAO extends Mock implements ClassesDAO {}

void main() {
  const service = Service(id: 's1', name: 'خدمة');
  const group = Group(id: 'g1', name: 'مجموعة');
  final singleDay = DateTimeRange(
    start: DateTime(2026, 7, 12),
    end: DateTime(2026, 7, 12),
  );

  late _MockMeetingsDAO dao;
  late _MockClassesDAO classesDao;

  setUpAll(() {
    registerFallbackValue(singleDay);
    registerFallbackValue(const ServiceAnalysisSubject(service));
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    dao = _MockMeetingsDAO();
    classesDao = _MockClassesDAO();
  });

  for (final (described, subject, servantsTitle) in [
    ('a group', const GroupAnalysisSubject(group), 'خدام المجموعة'),
    (
      "a group's meeting",
      MeetingAnalysisSubject(
        Meeting(
          id: 'm1',
          name: 'اجتماع',
          audience: MeetingAudience.personsAndServants,
          isArchived: false,
          groupId: group.id,
        ),
      ),
      'خدام المجموعة',
    ),
    (
      "a service's meeting",
      MeetingAnalysisSubject(
        Meeting(
          id: 'm1',
          name: 'اجتماع',
          audience: MeetingAudience.personsAndServants,
          isArchived: false,
          serviceId: service.id,
        ),
      ),
      'خدام كل السنوات',
    ),
    ('a service', const ServiceAnalysisSubject(service), 'خدام كل السنوات'),
  ]) {
    blocTest<MeetingsAnalysisCubit, MeetingsAnalysisState>(
      'the servants of $described are titled '
      '«$servantsTitle» when they serve all of it',
      setUp: () {
        when(
          () => dao.getMeetingsAttendanceAnalysis(
            subject: any(named: 'subject'),
            range: any(named: 'range'),
          ),
        ).thenAnswer(
          (_) async =>
              MeetingsAttendanceAnalysis(title: 'خدمة', meetings: const []),
        );
        when(
          () => classesDao.getClassesForService(
            serviceId: any(named: 'serviceId'),
          ),
        ).thenAnswer((_) async => const []);
        when(
          () => dao.getSingleDayRosterDemographics(
            subject: any(named: 'subject'),
            day: any(named: 'day'),
          ),
        ).thenAnswer(
          (_) async => const [
            SingleDayRosterMember(personId: 'p1', attended: true),
            SingleDayRosterMember(
              personId: 's1',
              attended: true,
              asServant: true,
            ),
          ],
        );
      },
      build: () => MeetingsAnalysisCubit(
        subject: subject,
        initialRangePreset: CustomDateTimeRangePreset(range: singleDay),
        dao: dao,
        classesDao: classesDao,
        analyticsService: AnalyticsService([
          RecordingAnalyticsProvider(),
        ], FakeLoggingService()),
      ),
      verify: (cubit) => expect(
        ((cubit.state as MeetingsAnalysisLoaded).analysis
                as SingleDayMeetingsAttendanceAnalysis)
            .breakdowns
            .last
            .rows
            .single
            .nameIn(t),
        servantsTitle,
      ),
    );
  }
}
