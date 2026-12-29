// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rule_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RuleView {
  @override
  bool operator ==(Object other) {
    final _this = this as RuleView;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RuleView &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.setByKind, _this.setByKind) ||
                other.setByKind == _this.setByKind) &&
            (identical(other.setByName, _this.setByName) ||
                other.setByName == _this.setByName) &&
            (identical(other.effectiveDate, _this.effectiveDate) ||
                other.effectiveDate == _this.effectiveDate) &&
            const DeepCollectionEquality().equals(
              other.weekdays,
              _this.weekdays,
            ) &&
            const DeepCollectionEquality().equals(
              other.offeredItems,
              _this.offeredItems,
            ) &&
            const DeepCollectionEquality().equals(
              other.ownItemsWeekdays,
              _this.ownItemsWeekdays,
            ) &&
            (identical(other.upcoming, _this.upcoming) ||
                other.upcoming == _this.upcoming) &&
            (identical(other.fullRuleSource, _this.fullRuleSource) ||
                other.fullRuleSource == _this.fullRuleSource) &&
            const DeepCollectionEquality().equals(
              other.groupRules,
              _this.groupRules,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as RuleView;
    return Object.hash(
      runtimeType,
      _this.source,
      _this.setByKind,
      _this.setByName,
      _this.effectiveDate,
      const DeepCollectionEquality().hash(_this.weekdays),
      const DeepCollectionEquality().hash(_this.offeredItems),
      const DeepCollectionEquality().hash(_this.ownItemsWeekdays),
      _this.upcoming,
      _this.fullRuleSource,
      const DeepCollectionEquality().hash(_this.groupRules),
    );
  }

  @override
  String toString() {
    final _this = this as RuleView;
    return 'RuleView(source: ${_this.source}, setByKind: ${_this.setByKind}, setByName: ${_this.setByName}, effectiveDate: ${_this.effectiveDate}, weekdays: ${_this.weekdays}, offeredItems: ${_this.offeredItems}, ownItemsWeekdays: ${_this.ownItemsWeekdays}, upcoming: ${_this.upcoming}, fullRuleSource: ${_this.fullRuleSource}, groupRules: ${_this.groupRules})';
  }
}
