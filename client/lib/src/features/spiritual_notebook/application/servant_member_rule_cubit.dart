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
  final CoreGroupRulesApi _groupRulesApi;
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
    CoreGroupRulesApi? groupRulesApi,
    CoreUserRole? role,
    FeatureFlagsRepository? featureFlags,
    this._level,
    this._part,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _groupRulesApi =
           groupRulesApi ??
           globalProviderContainer.read(coreGroupRulesApiProvider),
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

  /// «+ بند»: lists [newItem] for the editor, which puts it on every day of
  /// the week. A free item or a reading takes its key now, one no item of
  /// his rule has, and keeps it.
  void addItem(NewRuleItem newItem) {
    final current = state;
    if (current is! ServantMemberRuleLoaded ||
        current is ServantMemberRuleSaving) {
      return;
    }
    final listed = [
      ...current.rule.offeredItems,
      ...current.rule.weekdays.expand((day) => day.items),
      ...current.addedItems,
    ];
    final item = newItem.toRuleItemAmong(
      listed,
      newKeyHex: uuid.ruleItemKeyHex,
    );
    if (listed.any((held) => held.key == item.key)) return;
    emit(current.copyWith(addedItems: [...current.addedItems, item]));
  }

  /// Reads the books «قراية من الكتاب» picks from, once.
  Future<void> loadBooks() async {
    final current = state;
    if (current is! ServantMemberRuleLoaded ||
        current.books != null ||
        current.isLoadingBooks) {
      return;
    }
    emit(current.withBooks(isLoading: true));
    try {
      final books = await _groupRulesApi.getBibleBooks();
      if (state case final ServantMemberRuleLoaded loaded when !isClosed) {
        emit(loaded.withBooks(books: books));
      }
    } on CoreApiException catch (error) {
      if (state case final ServantMemberRuleLoaded loaded when !isClosed) {
        emit(loaded.withBooks(error: error));
      }
    }
  }

  /// Sends his rule from [effectiveDate] on. A reading new to it counts its
  /// chapters from that day; one already in it keeps its first day.
  Future<void> saveRule({
    required CairoDay effectiveDate,
    required List<RuleWeekday> weekdays,
  }) {
    final sent = [
      for (final day in weekdays)
        RuleWeekday(
          weekday: day.weekday,
          items: [
            for (final item in day.items)
              item.withReadingStart(effectiveDate.wire),
          ],
        ),
    ];

    return _save(
      action: #saveRule,
      content: (
        effectiveDate,
        jsonEncode([for (final day in sent) day.toWriteJson()]),
      ),
      write: (opId) => _supervisionApi.setPersonRule(
        personRef: _personRef,
        opId: opId,
        effectiveDate: effectiveDate.wire,
        weekdays: sent,
      ),
      // What «+ بند» added is in the saved rule now.
      apply: (loaded, rule) => ServantMemberRuleSaved.from(
        loaded.copyWith(rule: rule, addedItems: const []),
      ),
    );
  }

  Future<void> setLevel({required int level, required int part}) => _save(
    action: #setLevel,
    content: (level, part),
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
    required Object content,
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
    emit(ServantMemberRuleSaving.from(current));
    await runCoreWrite<T>(
      action: action,
      content: content,
      write: write,
      onSuccess: (result) => apply(_loadedNow(current), result),
      onFailure: (error) {
        final loaded = _loadedNow(current);

        return ServantMemberRuleSaveFailed.from(
          error is CoreForbiddenException
              ? loaded.copyWith(canSetRule: false)
              : loaded,
          error,
        );
      },
    );
  }

  /// The rule as it stands now, books read meanwhile included; [before]
  /// when the screen has moved on.
  ServantMemberRuleLoaded _loadedNow(ServantMemberRuleLoaded before) =>
      switch (state) {
        final ServantMemberRuleLoaded loaded => ServantMemberRuleLoaded.from(
          loaded,
        ),
        _ => ServantMemberRuleLoaded.from(before),
      };
}
