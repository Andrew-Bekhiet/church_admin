import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';
import 'package:equatable/equatable.dart';

/// Where the names of those who follow the notebook stand.
sealed class AnswerFollowersState extends Equatable {
  @override
  List<Object?> get props => [];

  const AnswerFollowersState();
}

final class AnswerFollowersLoading extends AnswerFollowersState {
  const AnswerFollowersLoading();
}

final class AnswerFollowersFailed extends AnswerFollowersState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const AnswerFollowersFailed(this.error);
}

final class AnswerFollowersLoaded extends AnswerFollowersState {
  final List<FollowerView> followers;

  @override
  List<Object?> get props => [followers];

  const AnswerFollowersLoaded(this.followers);
}
