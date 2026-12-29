import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:equatable/equatable.dart';

sealed class OwnItemsState extends Equatable {
  const OwnItemsState();
}

final class OwnItemsLoading extends OwnItemsState {
  @override
  List<Object?> get props => [];

  const OwnItemsLoading();
}

/// The feature is off for him or he serves nowhere.
final class OwnItemsHidden extends OwnItemsState {
  @override
  List<Object?> get props => [];

  const OwnItemsHidden();
}

final class OwnItemsLoadFailed extends OwnItemsState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const OwnItemsLoadFailed(this.error);
}

final class OwnItemsLoaded extends OwnItemsState {
  final OwnItems saved;

  RuleWeek get savedWeek => RuleWeek.of(saved.weekdays);

  @override
  List<Object?> get props => [saved];

  const OwnItemsLoaded(this.saved);
}
