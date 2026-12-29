import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Each read is logged for every member it shows, so a day is read only when
/// it is asked for, and kept while the cubit lives.
class CohortAnswersCubit extends Cubit<CohortAnswersState> {
  static const int _daysPerWeek = 7;

  static CairoDay _latestAsked(CairoDay today, Set<CoreWeekday> weekdays) =>
      _asks(weekdays, today) ? today : _nearestAsked(weekdays, today, step: -1);

  static CairoDay _nearestAsked(
    Set<CoreWeekday> weekdays,
    CairoDay from, {
    required int step,
  }) => Iterable.generate(
    _daysPerWeek,
    (index) => from.plusDays(step * (index + 1)),
  ).firstWhere((day) => _asks(weekdays, day));

  // A question with no weekday the app knows is taken to be asked every day.
  static bool _asks(Set<CoreWeekday> weekdays, CairoDay day) =>
      weekdays.isEmpty || weekdays.contains(day.weekday);

  final String _cohortId;
  final CohortQuestion _question;
  final CoreQuestionsApi _questionsApi;
  final PersonDirectoryResolver _resolver;
  final Map<CairoDay, CohortAnswersLoaded> _readDays = {};
  bool _isReading = false;

  bool get hasDayAfter =>
      CairoDay.today().daysSince(
        _nearestAsked(_question.weekdays, state.day, step: 1),
      ) >=
      0;

  CohortAnswersCubit({
    required this._cohortId,
    required CohortQuestion question,
    CoreQuestionsApi? questionsApi,
    PersonDirectoryResolver? resolver,
  }) : _question = question,
       _questionsApi =
           questionsApi ??
           globalProviderContainer.read(coreQuestionsApiProvider),
       _resolver =
           resolver ??
           globalProviderContainer.read(personDirectoryResolverProvider),
       super(
         CohortAnswersLoading(
           _latestAsked(CairoDay.today(), question.weekdays),
         ),
       );

  Future<void> load() => _show(state.day);

  Future<void> reload() {
    _readDays.remove(state.day);

    return load();
  }

  Future<void> showDayBefore() =>
      _show(_nearestAsked(_question.weekdays, state.day, step: -1));

  Future<void> showDayAfter() async {
    if (!hasDayAfter) return;

    await _show(_nearestAsked(_question.weekdays, state.day, step: 1));
  }

  // One read is on its way at a time, so a day passed over while it was is
  // never asked for.
  Future<void> _show(CairoDay day) async {
    if (_readDays[day] case final read?) {
      emit(read);

      return;
    }
    emit(CohortAnswersLoading(day));
    if (_isReading) return;
    _isReading = true;
    try {
      while (!isClosed && state is CohortAnswersLoading) {
        final wanted = state.day;
        final result = await _resultFor(wanted);
        if (!isClosed && state.day == wanted) emit(result);
      }
    } finally {
      _isReading = false;
    }
  }

  Future<CohortAnswersState> _resultFor(CairoDay day) async {
    try {
      return _readDays[day] = await _read(day);
    } on CoreApiException catch (error) {
      return CohortAnswersLoadFailed(day, error);
    }
  }

  Future<CohortAnswersLoaded> _read(CairoDay day) async {
    final answers = await _questionsApi.getCohortAnswers(
      _cohortId,
      itemKey: _question.key,
      day: day.wire,
    );

    return CohortAnswersLoaded(
      day,
      answers: answers,
      names: await _knownNamesOf(answers.items),
    );
  }

  Future<Map<String, String>> _knownNamesOf(List<FollowedAnswer> items) async {
    final directory = await _directoryOf(items);

    return {
      for (final FollowedAnswer(:personRef, :displayName) in items)
        if (displayName ?? _nameIn(directory[personRef]) case final name?)
          personRef: name,
    };
  }

  // Empty when the directory fails, as the answers are shown all the same.
  Future<Map<String, ResolvedPersonInfo>> _directoryOf(
    List<FollowedAnswer> items,
  ) async {
    try {
      return await _resolver.resolveAll([
        for (final answer in items) answer.personRef,
      ]);
    } on Exception {
      return const {};
    }
  }

  // Church Admin names a person it does not hold by his ref.
  String? _nameIn(ResolvedPersonInfo? person) =>
      person == null || person.displayName == person.personRef
      ? null
      : person.displayName;
}
