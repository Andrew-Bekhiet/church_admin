// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'core_push.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CorePush {
  @override
  bool operator ==(Object other) {
    final _this = this as CorePush;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CorePush &&
            (identical(other.code, _this.code) || other.code == _this.code) &&
            (identical(other.coreCohortId, _this.coreCohortId) ||
                other.coreCohortId == _this.coreCohortId) &&
            (identical(other.profileId, _this.profileId) ||
                other.profileId == _this.profileId) &&
            (identical(other.inboxItemId, _this.inboxItemId) ||
                other.inboxItemId == _this.inboxItemId));
  }

  @override
  int get hashCode {
    final _this = this as CorePush;
    return Object.hash(
      runtimeType,
      _this.code,
      _this.coreCohortId,
      _this.profileId,
      _this.inboxItemId,
    );
  }

  @override
  String toString() {
    final _this = this as CorePush;
    return 'CorePush(code: ${_this.code}, coreCohortId: ${_this.coreCohortId}, profileId: ${_this.profileId}, inboxItemId: ${_this.inboxItemId})';
  }
}
