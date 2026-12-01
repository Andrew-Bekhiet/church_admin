import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class ServantRuleState extends Equatable {
  final bool isLoading;
  final bool isSaving;
  final bool canEdit;
  final RuleView? rule;
  final String? errorMessage;

  @override
  List<Object?> get props => [isLoading, isSaving, canEdit, rule, errorMessage];

  const ServantRuleState({
    this.isLoading = false,
    this.isSaving = false,
    this.canEdit = true,
    this.rule,
    this.errorMessage,
  });

  ServantRuleState copyWith({
    bool? isLoading,
    bool? isSaving,
    bool? canEdit,
    RuleView? Function()? rule,
    String? Function()? errorMessage,
  }) => ServantRuleState(
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    canEdit: canEdit ?? this.canEdit,
    rule: rule != null ? rule() : this.rule,
    errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
  );
}
