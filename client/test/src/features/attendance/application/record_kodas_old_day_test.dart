import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/attendance/application/record_kodas_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_kodas_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_recording_mode.dart';
import 'package:church_admin/src/features/attendance/domain/models/kodas_record.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../utils.dart';
import '../support/record_kodas_fixture.dart';

void main() {
  final sunday = DateTime(2026, 9, 27);
  final nextSunday = DateTime(2026, 10, 4);
  final liturgy = RecordKodasFixture.meeting(id: 'liturgy');
  final mina = Person(id: 'mina', name: 'Mina');
  final mark = Person(id: 'mark', name: 'Mark');

  late RecordKodasFixture f;

  setUpAll(() => registerFallbackValue(liturgy));

  setUp(() {
    f = RecordKodasFixture();
    addTearDown(f.dispose);
  });
  tearDown(defaultTearDown);

  void followOldDay(RecordKodasCubit cubit) => cubit.follow(
    meeting: liturgy,
    day: sunday,
    mode: AttendanceRecordingMode.viewingOldDay,
  );

  blocTest<RecordKodasCubit, RecordKodasState>(
    'shows who took kodas without letting anyone be marked',
    setUp: () => f.server.seed([
      KodasRecord(id: 'k1', personId: mina.id, day: sunday),
    ]),
    build: () => f.createCubit(),
    act: (cubit) async {
      followOldDay(cubit);
      await f.settle();
      await cubit.toggleKodas(mina);
      await cubit.toggleKodas(mark);
    },
    verify: (cubit) {
      expect(
        cubit.state,
        isA<RecordKodasReady>().having(
          (s) => s.communicantIds,
          'communicantIds',
          {mina.id},
        ),
      );
      expect(f.server.recordsOn(sunday).single.personId, mina.id);
    },
  );

  blocTest<RecordKodasCubit, RecordKodasState>(
    'keeps the kodas setting of the meeting',
    build: () => f.createCubit(),
    act: (cubit) async {
      followOldDay(cubit);
      await f.settle();
      await cubit.changeVisibility(visible: false);
    },
    verify: (cubit) {
      expect(cubit.state.isVisible, isTrue);
      expect(f.savedMeeting, isNull);
    },
  );

  blocTest<RecordKodasCubit, RecordKodasState>(
    'records kodas once editing is switched on',
    build: () => f.createCubit(),
    act: (cubit) async {
      followOldDay(cubit);
      await f.settle();
      cubit.follow(
        meeting: liturgy,
        day: sunday,
        mode: AttendanceRecordingMode.editingOldDay,
      );
      await cubit.toggleKodas(mina);
    },
    verify: (_) => expect(f.server.recordsOn(sunday).single.personId, mina.id),
  );

  blocTest<RecordKodasCubit, RecordKodasState>(
    'still takes back a mark made on the day shown before it',
    build: () => f.createCubit(),
    act: (cubit) async {
      cubit.follow(
        meeting: liturgy,
        day: nextSunday,
        mode: AttendanceRecordingMode.recording,
      );
      await f.settle();
      await cubit.toggleKodas(mina);
      followOldDay(cubit);
      f.presenter.undoLast();
      await f.settle();
    },
    verify: (_) => expect(f.server.recordsOn(nextSunday), isEmpty),
  );

  blocTest<RecordKodasCubit, RecordKodasState>(
    'the kodas setting of a meeting stays as it is for a servant without the '
    'attendance right, who can still record kodas',
    build: () => f.createCubit(),
    act: (cubit) async {
      cubit.follow(
        meeting: liturgy,
        day: sunday,
        mode: AttendanceRecordingMode.withoutRight,
      );
      await f.settle();
      await cubit.changeVisibility(visible: false);
      await cubit.toggleKodas(mina);
    },
    verify: (cubit) {
      expect(cubit.state.isVisible, isTrue);
      expect(f.savedMeeting, isNull);
      expect(f.server.recordsOn(sunday).single.personId, mina.id);
    },
  );
}
