// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_range_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DayRangeItem {
  @override
  bool operator ==(Object other) {
    final _this = this as DayRangeItem;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DayRangeItem &&
            (identical(other.day, _this.day) || other.day == _this.day) &&
            (identical(other.complete, _this.complete) ||
                other.complete == _this.complete) &&
            (identical(other.marked, _this.marked) ||
                other.marked == _this.marked));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as DayRangeItem;
    return Object.hash(runtimeType, _this.day, _this.complete, _this.marked);
  }

  @override
  String toString() {
    final _this = this as DayRangeItem;
    return 'DayRangeItem(day: ${_this.day}, complete: ${_this.complete}, marked: ${_this.marked})';
  }
}
