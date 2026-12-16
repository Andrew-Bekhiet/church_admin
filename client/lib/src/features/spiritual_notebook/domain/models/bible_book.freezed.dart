// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'bible_book.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BibleBook {
  @override
  bool operator ==(Object other) {
    final _this = this as BibleBook;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BibleBook &&
            (identical(other.code, _this.code) || other.code == _this.code) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.chapters, _this.chapters) ||
                other.chapters == _this.chapters) &&
            (identical(other.testament, _this.testament) ||
                other.testament == _this.testament));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as BibleBook;
    return Object.hash(
      runtimeType,
      _this.code,
      _this.name,
      _this.chapters,
      _this.testament,
    );
  }

  @override
  String toString() {
    final _this = this as BibleBook;
    return 'BibleBook(code: ${_this.code}, name: ${_this.name}, chapters: ${_this.chapters}, testament: ${_this.testament})';
  }
}
