// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_verses.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DayVerses {
  @override
  bool operator ==(Object other) {
    final _this = this as DayVerses;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DayVerses &&
            (identical(other.book, _this.book) || other.book == _this.book) &&
            (identical(other.bookName, _this.bookName) ||
                other.bookName == _this.bookName) &&
            (identical(other.chapter, _this.chapter) ||
                other.chapter == _this.chapter) &&
            (identical(other.fromVerse, _this.fromVerse) ||
                other.fromVerse == _this.fromVerse) &&
            (identical(other.toVerse, _this.toVerse) ||
                other.toVerse == _this.toVerse) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as DayVerses;
    return Object.hash(
      runtimeType,
      _this.book,
      _this.bookName,
      _this.chapter,
      _this.fromVerse,
      _this.toVerse,
      _this.message,
    );
  }

  @override
  String toString() {
    final _this = this as DayVerses;
    return 'DayVerses(book: ${_this.book}, bookName: ${_this.bookName}, chapter: ${_this.chapter}, fromVerse: ${_this.fromVerse}, toVerse: ${_this.toVerse}, message: ${_this.message})';
  }
}
