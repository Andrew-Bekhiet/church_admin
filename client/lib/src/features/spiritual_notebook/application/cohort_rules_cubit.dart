import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// A class's or a service's rules, «قانون <الفصل>», and ending one of them.
/// Nothing reaches the Core while group rules are off
/// (`spiritual_notebook_group_rules`).
class CohortRulesCubit extends Cubit<CohortRulesState>
    with CoreWriteRunner<CohortRulesState> {
  final CoreGroupRulesApi _groupRulesApi;
  final FeatureFlagsRepository _featureFlags;
  final CoreCohort _cohort;
  @override
  final Uuid uuid;

  CohortRulesCubit({
    required this._cohort,
    this.uuid = const Uuid(),
    CoreGroupRulesApi? groupRulesApi,
    FeatureFlagsRepository? featureFlags,
  }) : _groupRulesApi =
           groupRulesApi ??
           globalProviderContainer.read(coreGroupRulesApiProvider),
       _featureFlags = featureFlags ?? FeatureFlagsRepository.I,
       super(const CohortRulesLoading());

  /// Reads the rules, the ended ones too once «خلص» was opened.
  Future<void> load() async {
    if (!_featureFlags.enableSpiritualNotebookGroupRules) {
      emit(const CohortRulesFeatureDisabled());

      return;
    }
    final includeEnded = switch (state) {
      CohortRulesLoaded(:final hasEnded) => hasEnded,
      _ => false,
    };
    if (state is! CohortRulesLoaded) emit(const CohortRulesLoading());
    try {
      final read = await _groupRulesApi.getCohortRules(
        _cohort.id,
        includeEnded: includeEnded,
      );
      if (isClosed) return;
      emit(
        CohortRulesLoaded(
          rules: read.rules,
          offered: read.offered,
          today: CairoDay.today(),
          canSetRule: _cohort.canSetGroupRule,
          hasEnded: includeEnded,
        ),
      );
    } on CoreFeatureDisabledException {
      if (!isClosed) emit(const CohortRulesFeatureDisabled());
    } on CoreApiException catch (error) {
      if (!isClosed) emit(CohortRulesLoadFailed(error));
    }
  }

  /// Reads the ended rules too, when «خلص» opens.
  Future<void> loadEnded() async {
    final current = state;
    if (current is! CohortRulesLoaded ||
        current.hasEnded ||
        current.isLoadingEnded) {
      return;
    }
    emit(current.copyWith(isLoadingEnded: true));
    try {
      final read = await _groupRulesApi.getCohortRules(
        _cohort.id,
        includeEnded: true,
      );
      if (isClosed) return;
      if (state case final CohortRulesLoaded latest) {
        emit(
          latest.copyWith(
            rules: read.rules,
            offered: read.offered,
            hasEnded: true,
            isLoadingEnded: false,
          ),
        );
      }
    } on CoreApiException catch (error) {
      if (isClosed) return;
      if (state case final CohortRulesLoaded latest) {
        emit(
          CohortRulesEndedLoadFailed.from(
            latest.copyWith(isLoadingEnded: false),
            error,
          ),
        );
      }
    }
  }

  /// Makes [endsOn] the last day of [rule]. Retrying the same end after a
  /// lost answer sends the same `op_id`.
  Future<void> endRule(GroupRule rule, CairoDay endsOn) async {
    final current = state;
    if (current is! CohortRulesLoaded || current.isEnding || !rule.canEdit) {
      return;
    }
    emit(current.copyWith(isEnding: true));
    await runCoreWrite<GroupRule>(
      action: (#endRule, rule.id),
      content: endsOn,
      write: (opId) => _groupRulesApi.endCohortRule(
        cohortId: _cohort.id,
        ruleId: rule.id,
        opId: opId,
        endsOn: endsOn.wire,
      ),
      onSuccess: (ended) => switch (state) {
        final CohortRulesLoaded latest => CohortRuleEnded.from(
          latest.copyWith(
            rules: latest.rules
                .map((shown) => shown.id == ended.id ? ended : shown)
                .toList(),
            isEnding: false,
          ),
        ),
        _ => null,
      },
      onFailure: (error) => switch (state) {
        final CohortRulesLoaded latest => CohortRuleEndFailed.from(
          latest.copyWith(isEnding: false),
          error,
        ),
        _ => null,
      },
    );
  }
}
