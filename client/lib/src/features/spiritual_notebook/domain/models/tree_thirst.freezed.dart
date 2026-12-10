// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tree_thirst.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TreeThirst {
  @override
  bool operator ==(Object other) {
    final _this = this as TreeThirst;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TreeThirst &&
            (identical(other.level, _this.level) ||
                other.level == _this.level) &&
            (identical(other.state, _this.state) ||
                other.state == _this.state) &&
            (identical(other.hours, _this.hours) ||
                other.hours == _this.hours) &&
            (identical(other.since, _this.since) ||
                other.since == _this.since) &&
            (identical(other.diesAt, _this.diesAt) ||
                other.diesAt == _this.diesAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as TreeThirst;
    return Object.hash(
      runtimeType,
      _this.level,
      _this.state,
      _this.hours,
      _this.since,
      _this.diesAt,
    );
  }

  @override
  String toString() {
    final _this = this as TreeThirst;
    return 'TreeThirst(level: ${_this.level}, state: ${_this.state}, hours: ${_this.hours}, since: ${_this.since}, diesAt: ${_this.diesAt})';
  }
}
