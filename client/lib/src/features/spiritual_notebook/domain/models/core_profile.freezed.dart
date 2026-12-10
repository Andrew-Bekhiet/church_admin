// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'core_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CoreProfile {
  @override
  bool operator ==(Object other) {
    final _this = this as CoreProfile;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CoreProfile &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.displayName, _this.displayName) ||
                other.displayName == _this.displayName) &&
            (identical(other.stage, _this.stage) ||
                other.stage == _this.stage) &&
            (identical(other.role, _this.role) || other.role == _this.role) &&
            (identical(other.programId, _this.programId) ||
                other.programId == _this.programId) &&
            const DeepCollectionEquality().equals(
              other.features,
              _this.features,
            ) &&
            (identical(other.pinProtected, _this.pinProtected) ||
                other.pinProtected == _this.pinProtected));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CoreProfile;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.displayName,
      _this.stage,
      _this.role,
      _this.programId,
      const DeepCollectionEquality().hash(_this.features),
      _this.pinProtected,
    );
  }

  @override
  String toString() {
    final _this = this as CoreProfile;
    return 'CoreProfile(id: ${_this.id}, displayName: ${_this.displayName}, stage: ${_this.stage}, role: ${_this.role}, programId: ${_this.programId}, features: ${_this.features}, pinProtected: ${_this.pinProtected})';
  }
}
