// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'leaderboard_data.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LeaderboardData {
  @override
  bool operator ==(Object other) {
    final _this = this as LeaderboardData;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LeaderboardData &&
            (identical(other.studyYear, _this.studyYear) ||
                other.studyYear == _this.studyYear) &&
            (identical(other.period, _this.period) ||
                other.period == _this.period) &&
            (identical(other.from, _this.from) || other.from == _this.from) &&
            (identical(other.to, _this.to) || other.to == _this.to) &&
            const DeepCollectionEquality().equals(
              other.studyYears,
              _this.studyYears,
            ) &&
            (identical(other.rules, _this.rules) ||
                other.rules == _this.rules) &&
            const DeepCollectionEquality().equals(other.items, _this.items));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LeaderboardData;
    return Object.hash(
      runtimeType,
      _this.studyYear,
      _this.period,
      _this.from,
      _this.to,
      const DeepCollectionEquality().hash(_this.studyYears),
      _this.rules,
      const DeepCollectionEquality().hash(_this.items),
    );
  }

  @override
  String toString() {
    final _this = this as LeaderboardData;
    return 'LeaderboardData(studyYear: ${_this.studyYear}, period: ${_this.period}, from: ${_this.from}, to: ${_this.to}, studyYears: ${_this.studyYears}, rules: ${_this.rules}, items: ${_this.items})';
  }
}
