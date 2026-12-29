import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/waiting_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/answer_draft_store.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft_id.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/stored_answer_draft.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const day = '2026-12-10';
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  const words = AnswerDraft(text: 'في القداس');

  AnswerDraftId idOf(String itemKey, {String on = day}) =>
      AnswerDraftId(profileId: 'profile-1', day: on, itemKey: itemKey);

  const stored = StoredAnswerDraft(
    draft: words,
    seen: SeenQuestion(text: '', visibility: AnswerVisibility.private),
  );

  DayView nextDay() => DayView.fromJson(const {
    'day': '2026-12-11',
    'items': [
      {'key': 'q_waits', 'type': 'check', 'target': 1},
    ],
  });

  DayView dayView() => DayView.fromJson({
    'day': day,
    'items': [
      {'key': 'q_waits', 'type': 'check', 'target': 1},
      {
        'key': 'q_saved',
        'type': 'check',
        'target': 1,
        'answer': {'text': 'في القداس'},
      },
      {'key': 'q_untouched', 'type': 'check', 'target': 1},
    ],
  });

  late AnswerDraftStore drafts;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    drafts = AnswerDraftStore(loggingService: LoggingService.I);
    for (final key in ['q_waits', 'q_saved']) {
      await drafts.write(idOf(key), stored);
    }
  });

  WaitingAnswersCubit build() => WaitingAnswersCubit(drafts: drafts);

  Future<void> load(WaitingAnswersCubit cubit, DayView shown) => withClock(
    noon,
    () => cubit.dropSavedDraftsThenLoad('profile-1', shown),
  );

  blocTest<WaitingAnswersCubit, Set<String>>(
    'names the questions with words the day does not show, and drops the '
    'drafts it does',
    build: build,
    act: (cubit) => load(cubit, dayView()),
    expect: () => [
      {'q_waits'},
    ],
    verify: (_) async => expect(await drafts.read(idOf('q_saved')), isNull),
  );

  blocTest<WaitingAnswersCubit, Set<String>>(
    'does not mark another day with the words of the day before',
    build: build,
    act: (cubit) async {
      await load(cubit, dayView());
      await load(cubit, nextDay());
    },
    expect: () => [
      {'q_waits'},
      <String>{},
      <String>{},
    ],
  );

  blocTest<WaitingAnswersCubit, Set<String>>(
    'ignores the answer for a day he has moved on from',
    build: build,
    act: (cubit) => (load(cubit, dayView()), load(cubit, nextDay())).wait,
    expect: () => [<String>{}],
  );

  blocTest<WaitingAnswersCubit, Set<String>>(
    'drops the drafts older than seven days and keeps the rest',
    setUp: () async {
      await drafts.write(idOf('q_waits', on: '2026-12-02'), stored);
      await drafts.write(idOf('q_waits', on: '2026-12-03'), stored);
    },
    build: build,
    act: (cubit) => load(cubit, dayView()),
    verify: (_) async {
      expect(await drafts.read(idOf('q_waits', on: '2026-12-02')), isNull);
      expect(await drafts.read(idOf('q_waits', on: '2026-12-03')), isNotNull);
    },
  );
}
