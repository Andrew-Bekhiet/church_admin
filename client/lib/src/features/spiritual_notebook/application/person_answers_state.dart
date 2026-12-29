import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

sealed class PersonAnswersState extends Equatable {
  bool get isShownOnPage => true;

  @override
  List<Object?> get props => const [];

  const PersonAnswersState();
}

final class PersonAnswersLoading extends PersonAnswersState {
  @override
  bool get isShownOnPage => false;

  const PersonAnswersLoading();
}

final class PersonAnswersHidden extends PersonAnswersState {
  @override
  bool get isShownOnPage => false;

  const PersonAnswersHidden();
}

final class PersonAnswersLoadFailed extends PersonAnswersState {
  final CoreApiException error;

  bool get canRetry => error is! CoreForbiddenException;

  @override
  List<Object?> get props => [error];

  const PersonAnswersLoadFailed(this.error);
}

final class PersonAnswersRetrying extends PersonAnswersLoadFailed {
  const PersonAnswersRetrying(super.error);
}

class PersonAnswersLoaded extends PersonAnswersState {
  static const int _shownOnPage = 3;

  /// Newest first, as far as they were read.
  final List<FollowedAnswer> answers;
  final String? nextCursor;

  List<FollowedAnswer> get lastWithWords => answers
      .whereNot((answer) => answer.text == null && answer.verse == null)
      .take(_shownOnPage)
      .toList();

  bool get hasNoAnswers => answers.isEmpty && nextCursor == null;

  bool get isReading => false;

  @override
  List<Object?> get props => [answers, nextCursor];

  const PersonAnswersLoaded({required this.answers, this.nextCursor});

  PersonAnswersLoaded.from(PersonAnswersLoaded loaded)
    : this(answers: loaded.answers, nextCursor: loaded.nextCursor);
}

final class PersonAnswersReloading extends PersonAnswersLoaded {
  @override
  bool get isReading => true;

  PersonAnswersReloading.from(super.loaded) : super.from();
}

final class PersonAnswersReloadFailed extends PersonAnswersLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  PersonAnswersReloadFailed.from(super.loaded, this.error) : super.from();
}

final class PersonAnswersLoadingMore extends PersonAnswersLoaded {
  @override
  bool get isReading => true;

  PersonAnswersLoadingMore.from(super.loaded) : super.from();
}

final class PersonAnswersMoreFailed extends PersonAnswersLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  PersonAnswersMoreFailed.from(super.loaded, this.error) : super.from();
}
