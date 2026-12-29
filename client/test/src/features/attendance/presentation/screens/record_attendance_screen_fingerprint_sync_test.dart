import 'dart:async';

import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_card.dart';
import 'package:church_admin/src/features/fingerprint_attendance/presentation/widgets/fingerprint_last_sync_indicator.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../shown_texts.dart';
import '../../../../utils.dart';

import 'record_attendance_screen_harness.dart';

void main() {
  const meeting = RecordAttendanceScreenHarness.meeting;
  const fridayMeeting = Meeting(
    id: 'friday-meeting',
    name: 'اجتماع الجمعة',
    audience: MeetingAudience.onlyPersons,
    isArchived: false,
    autoAttendanceWeekday: DateTime.friday,
    autoAttendanceStartTime: TimeOfDay(hour: 9, minute: 0),
    autoAttendanceEndTime: TimeOfDay(hour: 11, minute: 0),
  );
  final elapsedSinceLastSync = find.byKey(
    FingerprintLastSyncIndicatorKeys.elapsedSinceLastSync,
  );

  late RecordAttendanceScreenHarness screen;

  setUpAll(RecordAttendanceScreenHarness.registerFallbacks);

  setUp(() => screen = RecordAttendanceScreenHarness()..provideServices());

  tearDown(defaultTearDown);

  testWidgets(
    'a meeting that records attendance from fingerprint punches shows how '
    'long ago the fingerprint sync last reached the app',
    (tester) async {
      final lastSyncedAt = DateTime.utc(2026, 11, 20, 7, 5);
      final now = lastSyncedAt.add(const Duration(minutes: 3));
      when(
        screen.fingerprintSyncStatus.streamLastSyncedAtOrNullIfNeverSynced,
      ).thenAnswer((_) => Stream.value(lastSyncedAt));

      await withClock(Clock.fixed(now), () async {
        await screen.openScreenOf(
          tester,
          fridayMeeting,
        );

        expect(
          tester.textIn(
            elapsedSinceLastSync,
          ),
          'منذ 3 دقائق',
        );
      });
    },
  );

  testWidgets(
    'a fingerprint sync that arrives while the screen is open replaces the '
    'elapsed time of the previous one',
    (tester) async {
      final previousSync = DateTime.utc(2026, 11, 20, 7, 5);
      final arrivingSync = DateTime.utc(2026, 11, 20, 7, 15);
      final now = DateTime.utc(2026, 11, 20, 7, 17);
      final serverLastSyncedAt = StreamController<DateTime?>();
      addTearDown(serverLastSyncedAt.close);
      when(
        screen.fingerprintSyncStatus.streamLastSyncedAtOrNullIfNeverSynced,
      ).thenAnswer((_) => serverLastSyncedAt.stream);

      await withClock(Clock.fixed(now), () async {
        serverLastSyncedAt.add(previousSync);
        await screen.openScreenOf(
          tester,
          fridayMeeting,
        );

        serverLastSyncedAt.add(arrivingSync);
        await tester.pump();
        await tester.pump();

        expect(
          tester.textIn(
            elapsedSinceLastSync,
          ),
          'منذ دقيقتين',
        );
      });
    },
  );

  testWidgets(
    'a meeting without an automatic attendance schedule shows no fingerprint '
    'sync time',
    (tester) async {
      when(
        screen.fingerprintSyncStatus.streamLastSyncedAtOrNullIfNeverSynced,
      ).thenAnswer((_) => Stream.value(DateTime.utc(2026, 11, 20, 7, 5)));

      await screen.openScreenOf(tester, meeting);

      expect(find.byKey(FingerprintLastSyncIndicatorKeys.self), findsNothing);
    },
  );

  testWidgets(
    'a meeting without an automatic attendance schedule leaves the '
    'fingerprint sync status of the server unwatched',
    (tester) async {
      final lastSyncedAt = StreamController<DateTime?>.broadcast();
      addTearDown(lastSyncedAt.close);
      when(
        screen.fingerprintSyncStatus.streamLastSyncedAtOrNullIfNeverSynced,
      ).thenAnswer((_) => lastSyncedAt.stream);

      await screen.openScreenOf(tester, meeting);

      expect(lastSyncedAt.hasListener, isFalse);
    },
  );

  testWidgets(
    'the roster stays usable when the fingerprint sync status cannot be read',
    (tester) async {
      when(
        screen.fingerprintSyncStatus.streamLastSyncedAtOrNullIfNeverSynced,
      ).thenAnswer((_) => Stream.error(StateError('offline')));

      await screen.openScreenOf(
        tester,
        fridayMeeting,
      );

      expect(
        find.byKey(
          AttendancePersonCardKeys.entry(screen.mina.id, asServant: false),
        ),
        findsOneWidget,
      );
    },
  );
}
