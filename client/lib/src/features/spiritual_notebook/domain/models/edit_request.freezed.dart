// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'edit_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EditRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as EditRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EditRequest &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.personRef, _this.personRef) ||
                other.personRef == _this.personRef) &&
            (identical(other.displayName, _this.displayName) ||
                other.displayName == _this.displayName) &&
            (identical(other.state, _this.state) ||
                other.state == _this.state) &&
            const DeepCollectionEquality().equals(
              other.changes,
              _this.changes,
            ) &&
            const DeepCollectionEquality().equals(
              other.current,
              _this.current,
            ) &&
            (identical(other.note, _this.note) || other.note == _this.note) &&
            (identical(other.appliedIn, _this.appliedIn) ||
                other.appliedIn == _this.appliedIn) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as EditRequest;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.personRef,
      _this.displayName,
      _this.state,
      const DeepCollectionEquality().hash(_this.changes),
      const DeepCollectionEquality().hash(_this.current),
      _this.note,
      _this.appliedIn,
      _this.reason,
      _this.createdAt,
    );
  }

  @override
  String toString() {
    final _this = this as EditRequest;
    return 'EditRequest(id: ${_this.id}, personRef: ${_this.personRef}, displayName: ${_this.displayName}, state: ${_this.state}, changes: ${_this.changes}, current: ${_this.current}, note: ${_this.note}, appliedIn: ${_this.appliedIn}, reason: ${_this.reason}, createdAt: ${_this.createdAt})';
  }
}
