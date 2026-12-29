import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:equatable/equatable.dart';

sealed class ServantOwnMedalsState extends Equatable {
  @override
  List<Object?> get props => const [];

  const ServantOwnMedalsState();
}

final class ServantOwnMedalsLoading extends ServantOwnMedalsState {
  const ServantOwnMedalsLoading();
}

final class ServantOwnMedalsLoadFailed extends ServantOwnMedalsState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const ServantOwnMedalsLoadFailed(this.error);
}

/// The servant's own medals, earned and still locked.
final class ServantOwnMedalsLoaded extends ServantOwnMedalsState {
  final MedalCollection medals;

  @override
  List<Object?> get props => [medals];

  const ServantOwnMedalsLoaded(this.medals);
}
