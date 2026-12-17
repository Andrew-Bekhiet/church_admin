// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reaching_group_rule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReachingGroupRule {
  @override
  bool operator ==(Object other) {
    final _this = this as ReachingGroupRule;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReachingGroupRule &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.mode, _this.mode) || other.mode == _this.mode) &&
            (identical(other.cohortName, _this.cohortName) ||
                other.cohortName == _this.cohortName) &&
            (identical(other.startsOn, _this.startsOn) ||
                other.startsOn == _this.startsOn) &&
            (identical(other.endsOn, _this.endsOn) ||
                other.endsOn == _this.endsOn));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ReachingGroupRule;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.mode,
      _this.cohortName,
      _this.startsOn,
      _this.endsOn,
    );
  }

  @override
  String toString() {
    final _this = this as ReachingGroupRule;
    return 'ReachingGroupRule(id: ${_this.id}, mode: ${_this.mode}, cohortName: ${_this.cohortName}, startsOn: ${_this.startsOn}, endsOn: ${_this.endsOn})';
  }
}
