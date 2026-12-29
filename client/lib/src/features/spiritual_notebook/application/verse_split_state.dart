import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verse_split.dart';
import 'package:equatable/equatable.dart';

sealed class VerseSplitState extends Equatable {
  SplitChoice? get choice => null;

  @override
  List<Object?> get props => [choice];

  const VerseSplitState();
}

final class VerseSplitNotAsked extends VerseSplitState {
  const VerseSplitNotAsked();
}

final class VerseSplitAsking extends VerseSplitState {
  @override
  final SplitChoice choice;

  const VerseSplitAsking(this.choice);
}

final class VerseSplitCounted extends VerseSplitState {
  @override
  final SplitChoice choice;
  final VerseSplit split;

  @override
  List<Object?> get props => [choice, split];

  const VerseSplitCounted(this.choice, this.split);
}

final class VerseSplitFailed extends VerseSplitState {
  @override
  final SplitChoice choice;
  final CoreApiException error;

  @override
  List<Object?> get props => [choice, error];

  const VerseSplitFailed(this.choice, this.error);
}
