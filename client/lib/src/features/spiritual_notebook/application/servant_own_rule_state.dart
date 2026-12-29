import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:equatable/equatable.dart';

sealed class ServantOwnRuleState extends Equatable {
  @override
  List<Object?> get props => const [];

  const ServantOwnRuleState();
}

final class ServantOwnRuleLoading extends ServantOwnRuleState {
  const ServantOwnRuleLoading();
}

final class ServantOwnRuleLoadFailed extends ServantOwnRuleState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const ServantOwnRuleLoadFailed(this.error);
}

/// The servant's own rule; he reads it, the Core's priest or servants set it.
final class ServantOwnRuleLoaded extends ServantOwnRuleState {
  final RuleView rule;

  @override
  List<Object?> get props => [rule];

  const ServantOwnRuleLoaded(this.rule);
}
