// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'leaderboard_parts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LeaderboardParts {
  @override
  bool operator ==(Object other) {
    final _this = this as LeaderboardParts;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LeaderboardParts &&
            (identical(other.itemsDone, _this.itemsDone) ||
                other.itemsDone == _this.itemsDone) &&
            (identical(other.itemsPoints, _this.itemsPoints) ||
                other.itemsPoints == _this.itemsPoints) &&
            (identical(other.completeDays, _this.completeDays) ||
                other.completeDays == _this.completeDays) &&
            (identical(other.completeDaysPoints, _this.completeDaysPoints) ||
                other.completeDaysPoints == _this.completeDaysPoints) &&
            (identical(other.books, _this.books) ||
                other.books == _this.books) &&
            (identical(other.booksPoints, _this.booksPoints) ||
                other.booksPoints == _this.booksPoints));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LeaderboardParts;
    return Object.hash(
      runtimeType,
      _this.itemsDone,
      _this.itemsPoints,
      _this.completeDays,
      _this.completeDaysPoints,
      _this.books,
      _this.booksPoints,
    );
  }

  @override
  String toString() {
    final _this = this as LeaderboardParts;
    return 'LeaderboardParts(itemsDone: ${_this.itemsDone}, itemsPoints: ${_this.itemsPoints}, completeDays: ${_this.completeDays}, completeDaysPoints: ${_this.completeDaysPoints}, books: ${_this.books}, booksPoints: ${_this.booksPoints})';
  }
}
