// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notification_pref.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NotificationPref {
  @override
  bool operator ==(Object other) {
    final _this = this as NotificationPref;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NotificationPref &&
            (identical(other.kind, _this.kind) || other.kind == _this.kind) &&
            (identical(other.enabled, _this.enabled) ||
                other.enabled == _this.enabled) &&
            (identical(other.time, _this.time) || other.time == _this.time));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as NotificationPref;
    return Object.hash(runtimeType, _this.kind, _this.enabled, _this.time);
  }

  @override
  String toString() {
    final _this = this as NotificationPref;
    return 'NotificationPref(kind: ${_this.kind}, enabled: ${_this.enabled}, time: ${_this.time})';
  }
}
