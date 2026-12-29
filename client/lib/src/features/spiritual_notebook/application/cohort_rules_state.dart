import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_status.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:equatable/equatable.dart';

sealed class CohortRulesState extends Equatable {
  const CohortRulesState();
}

final class CohortRulesLoading extends CohortRulesState {
  @override
  List<Object?> get props => [];

  const CohortRulesLoading();
}

/// Group rules are off (`spiritual_notebook_group_rules`, or the Core's
/// `feature_disabled`): «الميزة دي لسه مش متاحة».
final class CohortRulesFeatureDisabled extends CohortRulesState {
  @override
  List<Object?> get props => [];

  const CohortRulesFeatureDisabled();
}

final class CohortRulesLoadFailed extends CohortRulesState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const CohortRulesLoadFailed(this.error);
}

/// The cohort's rules and those of the service above it.
class CohortRulesLoaded extends CohortRulesState {
  /// The running and coming rules, and the ended ones once [hasEnded].
  final List<GroupRule> rules;

  /// The program items a rule on the cohort may hold, which the editor
  /// offers.
  final List<RuleItem> offered;

  /// The Cairo day the rules were read on, which sorts them.
  final CairoDay today;

  /// Whether the caller may add a rule for the whole cohort.
  final bool canSetRule;

  /// Whether [rules] holds the ended rules too («خلص» was opened).
  final bool hasEnded;
  final bool isLoadingEnded;

  /// An end is on its way: every other end waits for it.
  final bool isEnding;

  @override
  List<Object?> get props => [
    rules,
    offered,
    today,
    canSetRule,
    hasEnded,
    isLoadingEnded,
    isEnding,
  ];

  const CohortRulesLoaded({
    required this.rules,
    required this.offered,
    required this.today,
    required this.canSetRule,
    this.hasEnded = false,
    this.isLoadingEnded = false,
    this.isEnding = false,
  });

  CohortRulesLoaded.from(CohortRulesLoaded loaded)
    : this(
        rules: loaded.rules,
        offered: loaded.offered,
        today: loaded.today,
        canSetRule: loaded.canSetRule,
        hasEnded: loaded.hasEnded,
        isLoadingEnded: loaded.isLoadingEnded,
        isEnding: loaded.isEnding,
      );

  List<GroupRule> rulesWith(GroupRuleStatus status) =>
      rules.where((rule) => rule.statusOn(today) == status).toList();

  CohortRulesLoaded copyWith({
    List<GroupRule>? rules,
    List<RuleItem>? offered,
    CairoDay? today,
    bool? hasEnded,
    bool? isLoadingEnded,
    bool? isEnding,
  }) => CohortRulesLoaded(
    rules: rules ?? this.rules,
    offered: offered ?? this.offered,
    today: today ?? this.today,
    canSetRule: canSetRule,
    hasEnded: hasEnded ?? this.hasEnded,
    isLoadingEnded: isLoadingEnded ?? this.isLoadingEnded,
    isEnding: isEnding ?? this.isEnding,
  );
}

final class CohortRuleEnded extends CohortRulesLoaded {
  CohortRuleEnded.from(super.loaded) : super.from();
}

final class CohortRuleEndFailed extends CohortRulesLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  CohortRuleEndFailed.from(super.loaded, this.error) : super.from();
}

/// «خلص» could not be read; the rest of the list stays.
final class CohortRulesEndedLoadFailed extends CohortRulesLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  CohortRulesEndedLoadFailed.from(super.loaded, this.error) : super.from();
}
