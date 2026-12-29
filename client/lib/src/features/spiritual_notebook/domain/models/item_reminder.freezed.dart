// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_reminder.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemReminder {
  @override
  bool operator ==(Object other) {
    final _this = this as ItemReminder;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ItemReminder &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            (identical(other.time, _this.time) || other.time == _this.time) &&
            (identical(other.defaultTime, _this.defaultTime) ||
                other.defaultTime == _this.defaultTime) &&
            (identical(other.name, _this.name) || other.name == _this.name));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ItemReminder;
    return Object.hash(
      runtimeType,
      _this.key,
      _this.enabled,
      _this.time,
      _this.defaultTime,
      _this.name,
    );
  }

  @override
  String toString() {
    final _this = this as ItemReminder;
    return 'ItemReminder(key: ${_this.key}, enabled: ${_this.enabled}, time: ${_this.time}, defaultTime: ${_this.defaultTime}, name: ${_this.name})';
  }
}
