// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cohort_answers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CohortAnswers {
  @override
  bool operator ==(Object other) {
    final _this = this as CohortAnswers;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CohortAnswers &&
            (identical(other.question, _this.question) ||
                other.question == _this.question) &&
            (identical(other.day, _this.day) || other.day == _this.day) &&
            (identical(other.counts, _this.counts) ||
                other.counts == _this.counts) &&
            const DeepCollectionEquality().equals(other.items, _this.items));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CohortAnswers;
    return Object.hash(
      runtimeType,
      _this.question,
      _this.day,
      _this.counts,
      const DeepCollectionEquality().hash(_this.items),
    );
  }

  @override
  String toString() {
    final _this = this as CohortAnswers;
    return 'CohortAnswers(question: ${_this.question}, day: ${_this.day}, counts: ${_this.counts}, items: ${_this.items})';
  }
}
