// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'program_streak_def.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProgramStreakDef {
  @override
  bool operator ==(Object other) {
    final _this = this as ProgramStreakDef;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProgramStreakDef &&
            const DeepCollectionEquality().equals(
              other.countedItems,
              _this.countedItems,
            ) &&
            const DeepCollectionEquality().equals(
              other.firstMilestones,
              _this.firstMilestones,
            ) &&
            (identical(other.milestoneEvery, _this.milestoneEvery) ||
                other.milestoneEvery == _this.milestoneEvery));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ProgramStreakDef;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.countedItems),
      const DeepCollectionEquality().hash(_this.firstMilestones),
      _this.milestoneEvery,
    );
  }

  @override
  String toString() {
    final _this = this as ProgramStreakDef;
    return 'ProgramStreakDef(countedItems: ${_this.countedItems}, firstMilestones: ${_this.firstMilestones}, milestoneEvery: ${_this.milestoneEvery})';
  }
}
