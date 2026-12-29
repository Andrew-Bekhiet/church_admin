import 'dart:async';

import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_kodas_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_card.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_search_bar.dart';
import 'package:church_admin/src/features/fingerprint_attendance/presentation/widgets/fingerprint_last_sync_indicator.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../support/record_attendance_screen_harness.dart';

void main() {
  const meeting = RecordAttendanceScreenHarness.meeting;
  final mina = RecordAttendanceScreenHarness.mina;
  const query = 'مين';
  late RecordAttendanceScreenHarness harness;

  Finder searchField() => find.descendant(
    of: find.byType(AttendanceSearchBar),
    matching: find.byType(TextField),
  );

  TextSelection? searchSelection(WidgetTester tester) =>
      tester.widget<TextField>(searchField()).controller?.selection;

  setUpAll(RecordAttendanceScreenHarness.setUpAll);

  setUp(() => harness = RecordAttendanceScreenHarness()..install());

  tearDown(defaultTearDown);

  Future<void> openScreenAndSearch(WidgetTester tester) async {
    await harness.open(tester, meeting);

    await tester.enterText(searchField(), query);
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
  }

  testWidgets(
    'marking a person present selects the whole search text so the next '
    'name types over it',
    (tester) async {
      await openScreenAndSearch(tester);

      await tester.tap(find.byType(AttendancePersonCard));
      await tester.pump();

      expect(
        searchSelection(tester),
        const TextSelection(baseOffset: 0, extentOffset: query.length),
      );
    },
  );

  testWidgets(
    'recording communion selects the whole search text so the next name '
    'types over it',
    (tester) async {
      await openScreenAndSearch(tester);

      await tester.tap(
        find.descendant(
          of: find.byType(AttendanceKodasToggle),
          matching: find.byType(InkWell),
        ),
      );
      await tester.pump();

      expect(
        searchSelection(tester),
        const TextSelection(baseOffset: 0, extentOffset: query.length),
      );
    },
  );

  testWidgets(
    'a meeting that records attendance from fingerprint punches shows how '
    'long ago the fingerprint sync last reached the app',
    (tester) async {
      final lastSyncedAt = DateTime.utc(2026, 11, 20, 7, 5);
      final now = lastSyncedAt.add(const Duration(minutes: 3));
      when(
        harness.fingerprintSyncStatus.streamLastSyncedAtOrNullIfNeverSynced,
      ).thenAnswer((_) => Stream.value(lastSyncedAt));

      await withClock(Clock.fixed(now), () async {
        await harness.open(
          tester,
          const Meeting(
            id: 'friday-meeting',
            name: 'اجتماع الجمعة',
            audience: MeetingAudience.onlyPersons,
            isArchived: false,
            autoAttendanceWeekday: DateTime.friday,
          ),
        );

        expect(
          tester
              .widget<Text>(
                find.byKey(
                  FingerprintLastSyncIndicatorKeys.elapsedSinceLastSync,
                ),
              )
              .data,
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
        harness.fingerprintSyncStatus.streamLastSyncedAtOrNullIfNeverSynced,
      ).thenAnswer((_) => serverLastSyncedAt.stream);

      await withClock(Clock.fixed(now), () async {
        serverLastSyncedAt.add(previousSync);
        await harness.open(
          tester,
          const Meeting(
            id: 'friday-meeting',
            name: 'اجتماع الجمعة',
            audience: MeetingAudience.onlyPersons,
            isArchived: false,
            autoAttendanceWeekday: DateTime.friday,
          ),
        );

        serverLastSyncedAt.add(arrivingSync);
        await tester.pump();
        await tester.pump();

        expect(
          tester
              .widget<Text>(
                find.byKey(
                  FingerprintLastSyncIndicatorKeys.elapsedSinceLastSync,
                ),
              )
              .data,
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
        harness.fingerprintSyncStatus.streamLastSyncedAtOrNullIfNeverSynced,
      ).thenAnswer((_) => Stream.value(DateTime.utc(2026, 11, 20, 7, 5)));

      await harness.open(tester, meeting);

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
        harness.fingerprintSyncStatus.streamLastSyncedAtOrNullIfNeverSynced,
      ).thenAnswer((_) => lastSyncedAt.stream);

      await harness.open(tester, meeting);

      expect(lastSyncedAt.hasListener, isFalse);
    },
  );

  testWidgets(
    'the roster stays usable when the fingerprint sync status cannot be read',
    (tester) async {
      when(
        harness.fingerprintSyncStatus.streamLastSyncedAtOrNullIfNeverSynced,
      ).thenAnswer((_) => Stream.error(StateError('offline')));

      await harness.open(
        tester,
        const Meeting(
          id: 'friday-meeting',
          name: 'اجتماع الجمعة',
          audience: MeetingAudience.onlyPersons,
          isArchived: false,
          autoAttendanceWeekday: DateTime.friday,
        ),
      );

      expect(
        find.byKey(AttendancePersonCardKeys.entry(mina.id, asServant: false)),
        findsOneWidget,
      );
    },
  );
}
