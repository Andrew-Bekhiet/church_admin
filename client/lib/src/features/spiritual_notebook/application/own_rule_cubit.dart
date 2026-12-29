import 'dart:convert';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_item_add_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/future_pair_wait.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/uuid_rule_item_key.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class OwnRuleCubit extends Cubit<OwnRuleState>
    with CoreWriteRunner<OwnRuleState> {
  final CoreNotebookApi _notebookApi;
  final String _profileId;
  @override
  final Uuid uuid;

  OwnRuleCubit({
    required this._profileId,
    this.uuid = const Uuid(),
    CoreNotebookApi? notebookApi,
  }) : _notebookApi =
           notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
       super(const OwnRuleLoading());

  Future<void> load() async {
    if (state is OwnRuleLoadFailed) emit(const OwnRuleLoading());
    OwnRuleState read;
    try {
      final own = await _notebookApi.getOwnItems(_profileId);
      read = own.isAvailable
          ? OwnRuleEditing(
              saved: own,
              ruleWeekdays: (await _notebookApi.getRule(
                _profileId,
              )).weekdaysHeldFrom(CairoDay.today()),
            )
          : const OwnRuleHidden();
    } on CoreFeatureDisabledException {
      read = const OwnRuleHidden();
    } on CoreApiException catch (error) {
      read = OwnRuleLoadFailed(error);
    }
    if (!isClosed) emit(read);
  }

  OwnItemAddResult addItem(NewRuleItem newItem) {
    final current = state;
    if (isClosed || current is! OwnRuleEditing || current is OwnRuleSaving) {
      return const OwnItemNotTaken();
    }
    final item = newItem.toRuleItemAmong(
      [
        ...current.saved.offeredItems,
        ...current.saved.weekdays.expand((day) => day.items),
        ...current.edits.items,
      ],
      newKeyHex: uuid.ruleItemKeyHex,
    );
    final days = newItem.days.difference(current.heldDaysOf(item.key));
    for (final day in current.draft.weekdays) {
      final weekday = CoreWeekday.values[day.weekday];
      if (days.contains(weekday) &&
          day.items.length >= OwnRuleEditing.maxItemsPerDay) {
        return OwnItemDayFull(weekday);
      }
    }
    _emitEdit(current, SetRuleItem(_asOwnItem(item), days));

    return const OwnItemAdded();
  }

  void editItem(RuleItemEdit edit) {
    final current = state;
    if (isClosed || current is! OwnRuleEditing || current is OwnRuleSaving) {
      return;
    }
    _emitEdit(current, switch (edit) {
      SetRuleQuestion(:final item, :final question, :final days) =>
        SetRuleQuestion(
          item,
          _asOwnQuestion(question),
          days,
        ),
      SetRuleVerses(:final item, :final verses, :final days) => SetRuleVerses(
        item,
        verses.withoutMessage(),
        days: days,
      ),
      SetRuleItem() || RemoveRuleItem() => edit,
    });
  }

  /// Sends his items from today, without what his rule has taken since, unless
  /// they were changed elsewhere meanwhile: the Core would take them over.
  Future<void> save() async {
    final current = state;
    if (current is! OwnRuleEditing ||
        current is OwnRuleSaving ||
        current.overfullDay != null) {
      return;
    }
    emit(OwnRuleSaving.from(current));
    final today = CairoDay.today();
    final held = await _readBeforeSaving(current);
    if (held == null) return;
    final (rule, there) = held;
    final draft = current.draft
        .withNewReadingsStartingOn(today)
        .withSplitsStartingOn(today);
    final sent = draft.withoutItemsHeldBy(rule.weekdaysHeldFrom(today));
    final thereWeek = RuleWeek.of(there.weekdays);
    final isOwnWrite = [sent, ?current.unsettled].any(thereWeek.writesSameAs);
    if (!there.isAvailable || thereWeek != current.savedWeek && !isOwnWrite) {
      _emitChangedElsewhere(current, there);

      return;
    }
    if (isOwnWrite && !isClosed) {
      emit(OwnRuleSaving.from(_latestEditing(current).readAs(there)));
    }
    await _send(
      current,
      sent,
      today: today,
      leftOut: draft.namesLeftOutOf(sent),
    );
  }

  // His rule and his items as the Core holds them; none when they could not
  // be read, which is then said.
  Future<(RuleView, OwnItems)?> _readBeforeSaving(
    OwnRuleEditing before,
  ) async {
    try {
      return await (
        _notebookApi.getRule(_profileId),
        _notebookApi.getOwnItems(_profileId),
      ).waitRethrowingFirstError();
    } on CoreApiException catch (error) {
      if (!isClosed) {
        emit(OwnRuleNotChecked.from(_latestEditing(before), error: error));
      }

      return null;
    }
  }

  Future<void> _send(
    OwnRuleEditing before,
    RuleWeek sent, {
    required CairoDay today,
    required List<String> leftOut,
  }) async {
    var isRefused = false;
    await runCoreWrite<OwnItems>(
      action: #save,
      content: (today, _writeBodyOf(sent)),
      write: (opId) => _notebookApi.setOwnItems(
        profileId: _profileId,
        opId: opId,
        effectiveDate: today.wire,
        weekdays: sent.weekdays,
      ),
      onSuccess: (own) =>
          own.effectiveDate == today.wire &&
              RuleWeek.of(own.weekdays).writesSameAs(sent)
          ? OwnRuleSaved.from(
              OwnRuleEditing(saved: own, ruleWeekdays: before.ruleWeekdays),
              leftOut: leftOut,
            )
          : OwnRuleSaveUnconfirmed.from(
              _latestEditing(before).readAs(
                own.isAvailable ? own : _latestEditing(before).saved,
                unsettled: sent,
              ),
            ),
      onFailure: (error) {
        if (error is CoreConflictException) {
          isRefused = true;

          return null;
        }
        final latest = _latestEditing(before);
        final isUnsettled =
            error is CoreNetworkException || error is CoreServerException;

        return OwnRuleSaveFailed.from(
          latest.readAs(latest.saved, unsettled: isUnsettled ? sent : null),
          error: error,
        );
      },
    );
    if (isRefused) await _readAgain(before);
  }

  // His edits, put on the items as the Core has them now.
  Future<void> _readAgain(OwnRuleEditing before) async {
    if (isClosed) return;
    try {
      _emitChangedElsewhere(
        before,
        await _notebookApi.getOwnItems(_profileId),
      );
    } on CoreApiException catch (error) {
      if (!isClosed) {
        emit(OwnRuleSaveFailed.from(_latestEditing(before), error: error));
      }
    }
  }

  void _emitChangedElsewhere(OwnRuleEditing before, OwnItems there) {
    if (isClosed) return;
    final latest = _latestEditing(before);
    emit(
      there.isAvailable
          ? OwnRuleChangedElsewhere.from(latest.readAs(there))
          : OwnRuleSaveWithdrawn.from(latest),
    );
  }

  String _writeBodyOf(RuleWeek week) =>
      jsonEncode([for (final day in week.weekdays) day.toWriteJson()]);

  OwnRuleEditing _latestEditing(OwnRuleEditing before) => switch (state) {
    final OwnRuleEditing now => now,
    _ => before,
  };

  void _emitEdit(OwnRuleEditing current, RuleItemEdit edit) => emit(
    current.withEdits(
      current.edits.withEdit(edit, savedWeek: current.savedWeek),
    ),
  );

  // His own questions are read by him alone and earn nothing, and his own
  // verses carry no message to himself.
  RuleItem _asOwnItem(RuleItem item) => item.copyWith(
    question: switch (item.question) {
      final question? => _asOwnQuestion(question),
      null => null,
    },
    verses: item.verses?.withoutMessage(),
  );

  RuleQuestion _asOwnQuestion(RuleQuestion question) => question.copyWith(
    visibility: AnswerVisibility.private,
    countsInPoints: false,
  );
}
