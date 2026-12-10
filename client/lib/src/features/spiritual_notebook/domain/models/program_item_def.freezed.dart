// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'program_item_def.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProgramItemDef {
  @override
  bool operator ==(Object other) {
    final _this = this as ProgramItemDef;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProgramItemDef &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.target, _this.target) ||
                other.target == _this.target) &&
            (identical(other.core, _this.core) || other.core == _this.core) &&
            (identical(other.reminderTime, _this.reminderTime) ||
                other.reminderTime == _this.reminderTime) &&
            (identical(other.calendar, _this.calendar) ||
                other.calendar == _this.calendar));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ProgramItemDef;
    return Object.hash(
      runtimeType,
      _this.key,
      _this.type,
      _this.target,
      _this.core,
      _this.reminderTime,
      _this.calendar,
    );
  }

  @override
  String toString() {
    final _this = this as ProgramItemDef;
    return 'ProgramItemDef(key: ${_this.key}, type: ${_this.type}, target: ${_this.target}, core: ${_this.core}, reminderTime: ${_this.reminderTime}, calendar: ${_this.calendar})';
  }
}
