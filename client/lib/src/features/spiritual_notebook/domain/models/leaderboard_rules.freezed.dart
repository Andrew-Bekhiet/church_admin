// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'leaderboard_rules.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LeaderboardRules {
  @override
  bool operator ==(Object other) {
    final _this = this as LeaderboardRules;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LeaderboardRules &&
            (identical(other.mark, _this.mark) || other.mark == _this.mark) &&
            (identical(other.completeDay, _this.completeDay) ||
                other.completeDay == _this.completeDay) &&
            (identical(other.finishedBook, _this.finishedBook) ||
                other.finishedBook == _this.finishedBook));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LeaderboardRules;
    return Object.hash(
      runtimeType,
      _this.mark,
      _this.completeDay,
      _this.finishedBook,
    );
  }

  @override
  String toString() {
    final _this = this as LeaderboardRules;
    return 'LeaderboardRules(mark: ${_this.mark}, completeDay: ${_this.completeDay}, finishedBook: ${_this.finishedBook})';
  }
}
