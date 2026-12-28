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
    await _read(
      includeEnded: includeEnded,
      onRead: (read) {
        forgetPendingWrites();

        return CohortRulesLoaded(
          rules: read.rules,
          offered: read.offered,
          today: CairoDay.today(),
          canSetRule: _cohort.canSetGroupRule,
          hasEnded: includeEnded,
        );
      },
      onError: (error) => error is CoreFeatureDisabledException
          ? const CohortRulesFeatureDisabled()
          : CohortRulesLoadFailed(error),
    );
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
    await _read(
      includeEnded: true,
      onRead: (read) => switch (state) {
        final CohortRulesLoaded latest => latest.copyWith(
          rules: read.rules,
          offered: read.offered,
          hasEnded: true,
          isLoadingEnded: false,
        ),
        _ => null,
      },
      onError: (error) => switch (state) {
        final CohortRulesLoaded latest => CohortRulesEndedLoadFailed.from(
          latest.copyWith(isLoadingEnded: false),
          error,
        ),
        _ => null,
      },
    );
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
    if (state case CohortRuleEndFailed(:final error) when error.isRefusal) {
      await _readAgainAfterRefusal();
    }
  }

  /// The list on screen is out of date once the Core refuses an end. It stays
  /// when it cannot be read, as the refusal is already said, and a newer read
  /// wins over this one.
  Future<void> _readAgainAfterRefusal() async {
    final before = state;
    if (isClosed || before is! CohortRulesLoaded) return;
    await _read(
      includeEnded: before.hasEnded,
      onRead: (read) => switch (state) {
        final CohortRulesLoaded latest
            when identical(latest.rules, before.rules) =>
          latest.copyWith(
            rules: read.rules,
            offered: read.offered,
            today: CairoDay.today(),
          ),
        _ => null,
      },
      onError: (_) => null,
    );
  }

  /// One read of the list; [onRead] and [onError] give the state it leaves,
  /// or none to keep what is shown.
  Future<void> _read({
    required bool includeEnded,
    required CohortRulesState? Function(CohortRules read) onRead,
    required CohortRulesState? Function(CoreApiException error) onError,
  }) async {
    CohortRulesState? next;
    try {
      final read = await _groupRulesApi.getCohortRules(
        _cohort.id,
        includeEnded: includeEnded,
      );
      if (isClosed) return;
      next = onRead(read);
    } on CoreApiException catch (error) {
      if (isClosed) return;
      next = onError(error);
    }
    if (next != null) emit(next);
  }
}
