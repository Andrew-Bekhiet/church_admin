// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'level_update_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LevelUpdateResult {
  @override
  bool operator ==(Object other) {
    final _this = this as LevelUpdateResult;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LevelUpdateResult &&
            (identical(other.level, _this.level) ||
                other.level == _this.level) &&
            (identical(other.part, _this.part) || other.part == _this.part) &&
            (identical(other.levelSince, _this.levelSince) ||
                other.levelSince == _this.levelSince) &&
            (identical(other.completeDays, _this.completeDays) ||
                other.completeDays == _this.completeDays) &&
            (identical(other.daysNeeded, _this.daysNeeded) ||
                other.daysNeeded == _this.daysNeeded));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LevelUpdateResult;
    return Object.hash(
      runtimeType,
      _this.level,
      _this.part,
      _this.levelSince,
      _this.completeDays,
      _this.daysNeeded,
    );
  }

  @override
  String toString() {
    final _this = this as LevelUpdateResult;
    return 'LevelUpdateResult(level: ${_this.level}, part: ${_this.part}, levelSince: ${_this.levelSince}, completeDays: ${_this.completeDays}, daysNeeded: ${_this.daysNeeded})';
  }
}
