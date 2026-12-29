// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'standing_question.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StandingQuestion {
  @override
  bool operator ==(Object other) {
    final _this = this as StandingQuestion;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StandingQuestion &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.answerKind, _this.answerKind) ||
                other.answerKind == _this.answerKind));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as StandingQuestion;
    return Object.hash(runtimeType, _this.key, _this.text, _this.answerKind);
  }

  @override
  String toString() {
    final _this = this as StandingQuestion;
    return 'StandingQuestion(key: ${_this.key}, text: ${_this.text}, answerKind: ${_this.answerKind})';
  }
}
