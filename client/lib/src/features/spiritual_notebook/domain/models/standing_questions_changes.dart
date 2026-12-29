import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class StandingQuestionsChanges extends Equatable {
  /// One for each standing question that is not as it was.
  final List<RuleItemEdit> edits;

  /// The questions written there; the editor gives each its key.
  final List<NewQuestionItem> written;

  bool get isEmpty => edits.isEmpty && written.isEmpty;

  @override
  List<Object?> get props => [edits, written];

  const StandingQuestionsChanges({
    this.edits = const [],
    this.written = const [],
  });
}
