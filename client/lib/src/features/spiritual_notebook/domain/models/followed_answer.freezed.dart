// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'followed_answer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FollowedAnswer {
  @override
  bool operator ==(Object other) {
    final _this = this as FollowedAnswer;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FollowedAnswer &&
            (identical(other.personRef, _this.personRef) ||
                other.personRef == _this.personRef) &&
            (identical(other.displayName, _this.displayName) ||
                other.displayName == _this.displayName) &&
            (identical(other.day, _this.day) || other.day == _this.day) &&
            (identical(other.itemKey, _this.itemKey) ||
                other.itemKey == _this.itemKey) &&
            (identical(other.questionText, _this.questionText) ||
                other.questionText == _this.questionText) &&
            (identical(other.isShared, _this.isShared) ||
                other.isShared == _this.isShared) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.verse, _this.verse) ||
                other.verse == _this.verse));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as FollowedAnswer;
    return Object.hash(
      runtimeType,
      _this.personRef,
      _this.displayName,
      _this.day,
      _this.itemKey,
      _this.questionText,
      _this.isShared,
      _this.text,
      _this.verse,
    );
  }
}
