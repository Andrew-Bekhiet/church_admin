import 'dart:convert';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// Reads and changes a cohort member's rule and level, as opposed to
/// [ServantOwnRuleCubit], the servant's own rule. Nothing reaches the Core
/// while follow-up is off (`spiritual_notebook_supervision`).
class ServantMemberRuleCubit extends Cubit<ServantMemberRuleState>
    with CoreWriteRunner<ServantMemberRuleState> {
  final CoreSupervisionApi _supervisionApi;
  final FeatureFlagsRepository _featureFlags;
  final String _personRef;
  final CoreUserRole _role;
  final CoreCohort _cohort;
  final int? _level;
  final int? _part;
  @override
  final Uuid uuid;

  /// A servants cohort's rules are the priest's alone; elsewhere `set_rule` on
  /// the cohort is needed.
  bool get _mayUserSetRule => _cohort.isServantsCohort
      ? _role.isPriest
      : _role.can(CoreServantPermission.setRule, _cohort);

  /// `cohort` is the one the servant follows the person through; `level`
  /// and `part` are the person's as last read.
  ServantMemberRuleCubit({
    required this._personRef,
    required this._cohort,
    this.uuid = const Uuid(),
    CoreSupervisionApi? supervisionApi,
    CoreUserRole? role,
    FeatureFlagsRepository? featureFlags,
    this._level,
    this._part,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _role = role ?? CoreUserRole.of(AuthBloc.I.currentUserData),
       _featureFlags = featureFlags ?? FeatureFlagsRepository.I,
       super(const ServantMemberRuleLoading());

  Future<void> loadRule() async {
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantMemberRuleComingSoon());

      return;
    }
    emit(const ServantMemberRuleLoading());
    try {
      final rule = await _supervisionApi.getPersonRule(_personRef);
      if (isClosed) return;
      emit(
        ServantMemberRuleLoaded(
          rule: rule,
          level: _level,
          part: _part,
          canSetRule: _mayUserSetRule,
        ),
      );
    } on CoreApiException catch (error) {
      if (!isClosed) emit(ServantMemberRuleLoadFailed(error));
    }
  }

  Future<void> saveRule({
    required CairoDay effectiveDate,
    required List<RuleWeekday> weekdays,
  }) => _save(
    action: (
      #saveRule,
      effectiveDate,
      jsonEncode([for (final day in weekdays) day.toWriteJson()]),
    ),
    write: (opId) => _supervisionApi.setPersonRule(
      personRef: _personRef,
      opId: opId,
      effectiveDate: effectiveDate.wire,
      weekdays: weekdays,
    ),
    apply: (loaded, rule) =>
        ServantMemberRuleSaved.from(loaded.copyWith(rule: rule)),
  );

  Future<void> setLevel({required int level, required int part}) => _save(
    action: (#setLevel, level, part),
    write: (opId) => _supervisionApi.setPersonLevel(
      personRef: _personRef,
      opId: opId,
      level: level,
      part: part,
    ),
    apply: (loaded, result) => ServantMemberLevelSaved.from(
      loaded.copyWith(level: result.level, part: result.part),
      result.levelSince,
    ),
  );

  /// Sends one change; a second waits until the first is answered. A 403 takes
  /// the editing away.
  Future<void> _save<T>({
    required Object action,
    required Future<T> Function(String opId) write,
    required ServantMemberRuleLoaded Function(
      ServantMemberRuleLoaded loaded,
      T result,
    )
    apply,
  }) async {
    final current = state;
    if (current is! ServantMemberRuleLoaded ||
        current is ServantMemberRuleSaving ||
        !current.canSetRule) {
      return;
    }
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantMemberRuleComingSoon());

      return;
    }
    final loaded = ServantMemberRuleLoaded.from(current);
    emit(ServantMemberRuleSaving.from(loaded));
    await runCoreWrite<T>(
      action: action,
      write: write,
      onSuccess: (result) => apply(loaded, result),
      onFailure: (error) => ServantMemberRuleSaveFailed.from(
        error is CoreForbiddenException
            ? loaded.copyWith(canSetRule: false)
            : loaded,
        error,
      ),
    );
  }
}
