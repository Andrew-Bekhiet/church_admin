// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'locked_medal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LockedMedal {
  @override
  bool operator ==(Object other) {
    final _this = this as LockedMedal;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LockedMedal &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.category, _this.category) ||
                other.category == _this.category) &&
            (identical(other.grade, _this.grade) ||
                other.grade == _this.grade) &&
            (identical(other.conditionType, _this.conditionType) ||
                other.conditionType == _this.conditionType) &&
            (identical(other.conditionAtLeast, _this.conditionAtLeast) ||
                other.conditionAtLeast == _this.conditionAtLeast) &&
            (identical(other.progress, _this.progress) ||
                other.progress == _this.progress));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LockedMedal;
    return Object.hash(
      runtimeType,
      _this.key,
      _this.category,
      _this.grade,
      _this.conditionType,
      _this.conditionAtLeast,
      _this.progress,
    );
  }

  @override
  String toString() {
    final _this = this as LockedMedal;
    return 'LockedMedal(key: ${_this.key}, category: ${_this.category}, grade: ${_this.grade}, conditionType: ${_this.conditionType}, conditionAtLeast: ${_this.conditionAtLeast}, progress: ${_this.progress})';
  }
}
