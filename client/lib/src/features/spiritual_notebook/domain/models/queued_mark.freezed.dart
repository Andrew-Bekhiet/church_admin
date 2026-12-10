// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'queued_mark.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$QueuedMark {
  @override
  bool operator ==(Object other) {
    final _this = this as QueuedMark;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is QueuedMark &&
            (identical(other.opId, _this.opId) || other.opId == _this.opId) &&
            (identical(other.profileId, _this.profileId) ||
                other.profileId == _this.profileId) &&
            (identical(other.day, _this.day) || other.day == _this.day) &&
            (identical(other.item, _this.item) || other.item == _this.item) &&
            (identical(other.value, _this.value) ||
                other.value == _this.value) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as QueuedMark;
    return Object.hash(
      runtimeType,
      _this.opId,
      _this.profileId,
      _this.day,
      _this.item,
      _this.value,
      _this.createdAt,
    );
  }

  @override
  String toString() {
    final _this = this as QueuedMark;
    return 'QueuedMark(opId: ${_this.opId}, profileId: ${_this.profileId}, day: ${_this.day}, item: ${_this.item}, value: ${_this.value}, createdAt: ${_this.createdAt})';
  }
}
