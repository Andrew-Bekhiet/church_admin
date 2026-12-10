// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'leaderboard_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LeaderboardEntry {
  @override
  bool operator ==(Object other) {
    final _this = this as LeaderboardEntry;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LeaderboardEntry &&
            (identical(other.rank, _this.rank) || other.rank == _this.rank) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.points, _this.points) ||
                other.points == _this.points) &&
            (identical(other.me, _this.me) || other.me == _this.me) &&
            (identical(other.parts, _this.parts) ||
                other.parts == _this.parts) &&
            (identical(other.personRef, _this.personRef) ||
                other.personRef == _this.personRef));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LeaderboardEntry;
    return Object.hash(
      runtimeType,
      _this.rank,
      _this.name,
      _this.points,
      _this.me,
      _this.parts,
      _this.personRef,
    );
  }

  @override
  String toString() {
    final _this = this as LeaderboardEntry;
    return 'LeaderboardEntry(rank: ${_this.rank}, name: ${_this.name}, points: ${_this.points}, me: ${_this.me}, parts: ${_this.parts}, personRef: ${_this.personRef})';
  }
}
