import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';

class RuleItemFormController extends AdvancedFormController {
  final RuleEntry entry;

  late final AdvancedMultiSelectFieldController<int, RuleItemError> days =
      AdvancedMultiSelectFieldController(
        initialValue: _held?.days ?? WeekdaySet.everyDay.days,
        options: [...WeekdaySet.everyDay.days],
        validator: (days) => days.isEmpty ? RuleItemError.noDay : null,
      );

  late final AdvancedTextFieldController<RuleItemError> target =
      AdvancedTextFieldController(
        initialValue: _initialTarget,
        validator: _validateTarget,
      );

  GroupedRuleItem? get _held => switch (entry) {
    HeldRuleEntry(:final held) => held,
    OfferedRuleEntry() => null,
  };

  String get _initialTarget => switch (_held) {
    final held? => held.target?.inArabicDigits ?? '',
    null => entry.item.target.inArabicDigits,
  };

  RuleItemFormController({required this.entry})
    : super(debugName: 'rule item') {
    registerFields([days, target]);
  }

  bool canStepTarget(int by) => switch (target.fieldValue.asTypedWholeNumber) {
    final typed? => by < 0 ? typed > 1 : typed < entry.item.highestTarget,
    null => true,
  };

  void stepTarget(int by) {
    final from = target.fieldValue.asTypedWholeNumber ?? entry.item.target;

    target.setValue(
      (from + by).clamp(1, entry.item.highestTarget).inArabicDigits,
    );
  }

  /// The change as filled in, or null when a field is wrong. It carries a
  /// target only when one other than the first shown was filled in, so each
  /// day otherwise keeps its own.
  Future<RuleItemEdit?> validatedEdit() async {
    if (!await validate()) return null;

    return SetRuleItemDays(
      days.fieldValue,
      target: entry.item.isCheck || _isAsOpened(target.fieldValue)
          ? null
          : target.fieldValue.asTypedWholeNumber,
    );
  }

  RuleItemError? _validateTarget(String typed) {
    if (_isAsOpened(typed)) return null;

    return switch (typed.asTypedWholeNumber) {
      final number? when number >= 1 && number <= entry.item.highestTarget =>
        null,
      _ => RuleItemError.targetOutOfRange,
    };
  }

  bool _isAsOpened(String typed) =>
      typed == _initialTarget ||
      typed.asTypedWholeNumber != null &&
          typed.asTypedWholeNumber == _initialTarget.asTypedWholeNumber;
}
