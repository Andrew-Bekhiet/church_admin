// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_rule_version.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GroupRuleVersion {
  @override
  bool operator ==(Object other) {
    final _this = this as GroupRuleVersion;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GroupRuleVersion &&
            (identical(other.effectiveDate, _this.effectiveDate) ||
                other.effectiveDate == _this.effectiveDate) &&
            const DeepCollectionEquality().equals(
              other.weekdays,
              _this.weekdays,
            ) &&
            (identical(other.mode, _this.mode) || other.mode == _this.mode) &&
            (identical(other.setByName, _this.setByName) ||
                other.setByName == _this.setByName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as GroupRuleVersion;
    return Object.hash(
      runtimeType,
      _this.effectiveDate,
      const DeepCollectionEquality().hash(_this.weekdays),
      _this.mode,
      _this.setByName,
    );
  }

  @override
  String toString() {
    final _this = this as GroupRuleVersion;
    return 'GroupRuleVersion(effectiveDate: ${_this.effectiveDate}, weekdays: ${_this.weekdays}, mode: ${_this.mode}, setByName: ${_this.setByName})';
  }
}
