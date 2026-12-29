import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/typed_whole_number.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:collection/collection.dart';

class RuleItemFormController extends AdvancedFormController {
  final RuleEntry entry;

  late final AdvancedMultiSelectFieldController<CoreWeekday, RuleItemError>
  days = AdvancedMultiSelectFieldController(
    initialValue: entry.lastHeld?.days ?? WeekdaySet.everyDay.days,
    options: [...WeekdaySet.everyDay.days],
    validator: (days) => days.isEmpty ? RuleItemError.noDay : null,
  );

  late final AdvancedTextFieldController<RuleItemError> target =
      AdvancedTextFieldController(
        initialValue: _initialTarget,
        validator: _validateTarget,
      );

  String get _initialTarget => switch (entry.lastHeld) {
    final from? => from.commonTarget?.inArabicDigits ?? '',
    null => entry.item.target.inArabicDigits,
  };

  RuleItemFormController({required this.entry})
    : super(debugName: 'rule item') {
    registerFields([days, target]);
  }

  bool canStepTarget(int by) => switch (target.fieldValue.asTypedWholeNumber) {
    final typed? => by < 0 ? typed > 1 : typed < entry.item.maxTarget,
    null => true,
  };

  void stepTarget(int by) {
    final from = target.fieldValue.asTypedWholeNumber ?? entry.item.target;

    target.setValue(
      (from + by).clamp(1, entry.item.maxTarget).inArabicDigits,
    );
  }

  /// The change as filled in, or null when a field is wrong. It carries a
  /// target only when one other than the first shown was filled in, so each
  /// day otherwise keeps its own.
  Future<RuleItemEdit?> validatedEdit() async {
    if (!await validate()) return null;

    // Left as they were, the days stay those of whichever rule the edit lands on.
    final isOnItsDays = switch (entry) {
      HeldRuleEntry(:final held) => const SetEquality<CoreWeekday>().equals(
        days.fieldValue,
        held.days,
      ),
      OfferedRuleEntry() => false,
    };

    return SetRuleItem(
      entry.item,
      isOnItsDays ? null : days.fieldValue,
      target: entry.item.isCheck || _isAsOpened(target.fieldValue)
          ? null
          : target.fieldValue.asTypedWholeNumber,
    );
  }

  RuleItemError? _validateTarget(String typed) {
    if (_isAsOpened(typed)) return null;

    return switch (typed.asTypedWholeNumber) {
      final number? when number >= 1 && number <= entry.item.maxTarget => null,
      _ => RuleItemError.targetOutOfRange,
    };
  }

  bool _isAsOpened(String typed) =>
      typed == _initialTarget ||
      typed.asTypedWholeNumber != null &&
          typed.asTypedWholeNumber == _initialTarget.asTypedWholeNumber;
}
