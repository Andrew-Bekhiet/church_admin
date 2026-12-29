import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:equatable/equatable.dart';

/// How the servant's class did today, for «فصلي» on the home.
sealed class ServantClassFiguresState extends Equatable {
  const ServantClassFiguresState();
}

final class ServantClassFiguresLoading extends ServantClassFiguresState {
  @override
  List<Object?> get props => [];

  const ServantClassFiguresLoading();
}

/// Follow-up is off (`spiritual_notebook_supervision`): «قريبا», and nothing
/// was asked of the Core.
final class ServantClassFiguresComingSoon extends ServantClassFiguresState {
  @override
  List<Object?> get props => [];

  const ServantClassFiguresComingSoon();
}

final class ServantClassFiguresLoadFailed extends ServantClassFiguresState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const ServantClassFiguresLoadFailed(this.error);
}

final class ServantClassFiguresLoaded extends ServantClassFiguresState {
  final CohortSummary summary;

  @override
  List<Object?> get props => [summary];

  const ServantClassFiguresLoaded(this.summary);
}
