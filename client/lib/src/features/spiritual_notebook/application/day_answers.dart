import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:equatable/equatable.dart';

/// Where the answers of one day of a member stand, out of what was read of
/// his answers.
sealed class DayAnswers extends Equatable {
  final List<FollowedAnswer> found;

  @override
  List<Object?> get props => [found];

  const DayAnswers(this.found);
}

final class DayAnswersReading extends DayAnswers {
  const DayAnswersReading(super.found);
}

final class DayAnswersSettled extends DayAnswers {
  const DayAnswersSettled(super.found);
}

/// The day is older than one sheet reads back to.
final class DayAnswersOutOfReach extends DayAnswers {
  const DayAnswersOutOfReach(super.found);
}

final class DayAnswersFailed extends DayAnswers {
  final bool canRetry;

  @override
  List<Object?> get props => [...super.props, canRetry];

  const DayAnswersFailed({
    required this.canRetry,
    List<FollowedAnswer> found = const [],
  }) : super(found);
}
