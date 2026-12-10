// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rule_weekday.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RuleWeekday {
  @override
  bool operator ==(Object other) {
    final _this = this as RuleWeekday;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RuleWeekday &&
            (identical(other.weekday, _this.weekday) ||
                other.weekday == _this.weekday) &&
            const DeepCollectionEquality().equals(other.items, _this.items));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as RuleWeekday;
    return Object.hash(
      runtimeType,
      _this.weekday,
      const DeepCollectionEquality().hash(_this.items),
    );
  }

  @override
  String toString() {
    final _this = this as RuleWeekday;
    return 'RuleWeekday(weekday: ${_this.weekday}, items: ${_this.items})';
  }
}
