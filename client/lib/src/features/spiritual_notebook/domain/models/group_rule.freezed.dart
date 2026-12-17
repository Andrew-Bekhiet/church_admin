// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'group_rule.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GroupRule {
  @override
  bool operator ==(Object other) {
    final _this = this as GroupRule;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GroupRule &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.cohortId, _this.cohortId) ||
                other.cohortId == _this.cohortId) &&
            (identical(other.cohortName, _this.cohortName) ||
                other.cohortName == _this.cohortName) &&
            const DeepCollectionEquality().equals(
              other.audiences,
              _this.audiences,
            ) &&
            (identical(other.mode, _this.mode) || other.mode == _this.mode) &&
            (identical(other.startsOn, _this.startsOn) ||
                other.startsOn == _this.startsOn) &&
            (identical(other.endsOn, _this.endsOn) ||
                other.endsOn == _this.endsOn) &&
            (identical(other.canEdit, _this.canEdit) ||
                other.canEdit == _this.canEdit) &&
            (identical(other.setByName, _this.setByName) ||
                other.setByName == _this.setByName) &&
            (identical(other.reaches, _this.reaches) ||
                other.reaches == _this.reaches) &&
            (identical(other.current, _this.current) ||
                other.current == _this.current) &&
            (identical(other.next, _this.next) || other.next == _this.next));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as GroupRule;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.cohortId,
      _this.cohortName,
      const DeepCollectionEquality().hash(_this.audiences),
      _this.mode,
      _this.startsOn,
      _this.endsOn,
      _this.canEdit,
      _this.setByName,
      _this.reaches,
      _this.current,
      _this.next,
    );
  }

  @override
  String toString() {
    final _this = this as GroupRule;
    return 'GroupRule(id: ${_this.id}, cohortId: ${_this.cohortId}, cohortName: ${_this.cohortName}, audiences: ${_this.audiences}, mode: ${_this.mode}, startsOn: ${_this.startsOn}, endsOn: ${_this.endsOn}, canEdit: ${_this.canEdit}, setByName: ${_this.setByName}, reaches: ${_this.reaches}, current: ${_this.current}, next: ${_this.next})';
  }
}
