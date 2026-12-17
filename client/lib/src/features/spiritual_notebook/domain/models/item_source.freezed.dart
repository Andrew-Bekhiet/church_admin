// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_source.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemSource {
  @override
  bool operator ==(Object other) {
    final _this = this as ItemSource;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ItemSource &&
            (identical(other.kind, _this.kind) || other.kind == _this.kind) &&
            (identical(other.cohortId, _this.cohortId) ||
                other.cohortId == _this.cohortId) &&
            (identical(other.cohortName, _this.cohortName) ||
                other.cohortName == _this.cohortName) &&
            (identical(other.ruleId, _this.ruleId) ||
                other.ruleId == _this.ruleId) &&
            (identical(other.setByName, _this.setByName) ||
                other.setByName == _this.setByName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ItemSource;
    return Object.hash(
      runtimeType,
      _this.kind,
      _this.cohortId,
      _this.cohortName,
      _this.ruleId,
      _this.setByName,
    );
  }

  @override
  String toString() {
    final _this = this as ItemSource;
    return 'ItemSource(kind: ${_this.kind}, cohortId: ${_this.cohortId}, cohortName: ${_this.cohortName}, ruleId: ${_this.ruleId}, setByName: ${_this.setByName})';
  }
}
