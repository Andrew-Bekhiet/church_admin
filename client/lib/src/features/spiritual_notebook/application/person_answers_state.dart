import 'package:church_admin/src/features/spiritual_notebook/application/day_answers.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

sealed class PersonAnswersState extends Equatable {
  bool get isShownOnPage => true;

  @override
  List<Object?> get props => const [];

  const PersonAnswersState();

  DayAnswers answersFor(DayView day) => day.answeredQuestionKeys.isEmpty
      ? const DayAnswersSettled([])
      : _answersOfAsked(day);

  DayAnswers _answersOfAsked(DayView day);
}

final class PersonAnswersLoading extends PersonAnswersState {
  @override
  bool get isShownOnPage => false;

  const PersonAnswersLoading();

  @override
  DayAnswers _answersOfAsked(DayView day) => const DayAnswersReading([]);
}

final class PersonAnswersHidden extends PersonAnswersState {
  @override
  bool get isShownOnPage => false;

  const PersonAnswersHidden();

  @override
  DayAnswers _answersOfAsked(DayView day) => const DayAnswersSettled([]);
}

final class PersonAnswersLoadFailed extends PersonAnswersState {
  final CoreApiException error;

  bool get canRetry => error is! CoreForbiddenException;

  @override
  List<Object?> get props => [error];

  const PersonAnswersLoadFailed(this.error);

  @override
  DayAnswers _answersOfAsked(DayView day) =>
      DayAnswersFailed(canRetry: canRetry);
}

final class PersonAnswersRetrying extends PersonAnswersLoadFailed {
  const PersonAnswersRetrying(super.error);

  @override
  DayAnswers _answersOfAsked(DayView day) => const DayAnswersReading([]);
}

class PersonAnswersLoaded extends PersonAnswersState {
  static const int _shownOnPage = 3;

  // One day's sheet reads no further back than this: each page is a logged
  // read, and an old day could be a year of them away.
  static const int _pagesForADay = 4;

  /// Newest first, as far as they were read.
  final List<FollowedAnswer> answers;
  final String? nextCursor;
  final int pagesRead;

  bool get isAtDayReadLimit => pagesRead >= _pagesForADay;

  List<FollowedAnswer> get lastWithWords => answers
      .whereNot((answer) => answer.text == null && answer.verse == null)
      .take(_shownOnPage)
      .toList();

  bool get hasNoAnswers => answers.isEmpty && nextCursor == null;

  bool get isReading => false;

  @override
  List<Object?> get props => [answers, nextCursor, pagesRead];

  const PersonAnswersLoaded({
    required this.answers,
    this.pagesRead = 1,
    this.nextCursor,
  });

  PersonAnswersLoaded.from(PersonAnswersLoaded loaded)
    : this(
        answers: loaded.answers,
        nextCursor: loaded.nextCursor,
        pagesRead: loaded.pagesRead,
      );

  bool hasReadAllOf(String day) =>
      nextCursor == null || (answers.lastOrNull?.day.compareTo(day) ?? 0) < 0;

  List<FollowedAnswer> answersOn(String day) =>
      answers.where((answer) => answer.day == day).toList();

  bool holdsEvery(Set<String> itemKeys, {required String day}) => answersOn(
    day,
  ).map((answer) => answer.itemKey).toSet().containsAll(itemKeys);

  @override
  DayAnswers _answersOfAsked(DayView day) {
    final askedKeys = day.answeredQuestionKeys;
    final found = answersOn(
      day.day,
    ).where((answer) => askedKeys.contains(answer.itemKey)).toList();

    return hasReadAllOf(day.day) && holdsEvery(askedKeys, day: day.day)
        ? DayAnswersSettled(found)
        : _shortOf(day.day, found);
  }

  DayAnswers _shortOf(String day, List<FollowedAnswer> found) => switch (day) {
    _ when hasReadAllOf(day) => DayAnswersSettled(found),
    _ when isAtDayReadLimit => DayAnswersOutOfReach(found),
    _ => DayAnswersReading(found),
  };
}

final class PersonAnswersReloading extends PersonAnswersLoaded {
  @override
  bool get isReading => true;

  PersonAnswersReloading.from(super.loaded) : super.from();

  @override
  DayAnswers _shortOf(String day, List<FollowedAnswer> found) =>
      DayAnswersReading(found);
}

final class PersonAnswersReloadFailed extends PersonAnswersLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  PersonAnswersReloadFailed.from(super.loaded, this.error) : super.from();

  @override
  DayAnswers _shortOf(String day, List<FollowedAnswer> found) =>
      hasReadAllOf(day)
      ? DayAnswersFailed(canRetry: true, found: found)
      : super._shortOf(day, found);
}

final class PersonAnswersLoadingMore extends PersonAnswersLoaded {
  @override
  bool get isReading => true;

  PersonAnswersLoadingMore.from(super.loaded) : super.from();

  @override
  DayAnswers _shortOf(String day, List<FollowedAnswer> found) =>
      DayAnswersReading(found);
}

final class PersonAnswersMoreFailed extends PersonAnswersLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  PersonAnswersMoreFailed.from(super.loaded, this.error) : super.from();

  @override
  DayAnswers _shortOf(String day, List<FollowedAnswer> found) =>
      DayAnswersFailed(canRetry: true, found: found);
}
