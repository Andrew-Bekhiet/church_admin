// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'progress_snapshot.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProgressSnapshot {
  @override
  bool operator ==(Object other) {
    final _this = this as ProgressSnapshot;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProgressSnapshot &&
            (identical(other.streak, _this.streak) ||
                other.streak == _this.streak) &&
            (identical(other.longestStreak, _this.longestStreak) ||
                other.longestStreak == _this.longestStreak) &&
            (identical(other.level, _this.level) ||
                other.level == _this.level) &&
            (identical(other.part, _this.part) || other.part == _this.part) &&
            (identical(other.completeDays, _this.completeDays) ||
                other.completeDays == _this.completeDays) &&
            (identical(other.daysNeeded, _this.daysNeeded) ||
                other.daysNeeded == _this.daysNeeded) &&
            (identical(other.streakMilestone, _this.streakMilestone) ||
                other.streakMilestone == _this.streakMilestone) &&
            (identical(other.tree, _this.tree) || other.tree == _this.tree));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ProgressSnapshot;
    return Object.hash(
      runtimeType,
      _this.streak,
      _this.longestStreak,
      _this.level,
      _this.part,
      _this.completeDays,
      _this.daysNeeded,
      _this.streakMilestone,
      _this.tree,
    );
  }

  @override
  String toString() {
    final _this = this as ProgressSnapshot;
    return 'ProgressSnapshot(streak: ${_this.streak}, longestStreak: ${_this.longestStreak}, level: ${_this.level}, part: ${_this.part}, completeDays: ${_this.completeDays}, daysNeeded: ${_this.daysNeeded}, streakMilestone: ${_this.streakMilestone}, tree: ${_this.tree})';
  }
}
