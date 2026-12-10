// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'follower_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FollowerView {
  @override
  bool operator ==(Object other) {
    final _this = this as FollowerView;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FollowerView &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.role, _this.role) || other.role == _this.role) &&
            const DeepCollectionEquality().equals(
              other.permissions,
              _this.permissions,
            ) &&
            (identical(other.lastViewedAt, _this.lastViewedAt) ||
                other.lastViewedAt == _this.lastViewedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as FollowerView;
    return Object.hash(
      runtimeType,
      _this.name,
      _this.role,
      const DeepCollectionEquality().hash(_this.permissions),
      _this.lastViewedAt,
    );
  }

  @override
  String toString() {
    final _this = this as FollowerView;
    return 'FollowerView(name: ${_this.name}, role: ${_this.role}, permissions: ${_this.permissions}, lastViewedAt: ${_this.lastViewedAt})';
  }
}
