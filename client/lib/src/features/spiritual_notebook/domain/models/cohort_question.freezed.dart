// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cohort_question.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CohortQuestion {
  @override
  bool operator ==(Object other) {
    final _this = this as CohortQuestion;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CohortQuestion &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.question, _this.question) ||
                other.question == _this.question) &&
            const DeepCollectionEquality().equals(
              other.weekdays,
              _this.weekdays,
            ) &&
            (identical(other.ruleId, _this.ruleId) ||
                other.ruleId == _this.ruleId) &&
            (identical(other.cohortName, _this.cohortName) ||
                other.cohortName == _this.cohortName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CohortQuestion;
    return Object.hash(
      runtimeType,
      _this.key,
      _this.question,
      const DeepCollectionEquality().hash(_this.weekdays),
      _this.ruleId,
      _this.cohortName,
    );
  }

  @override
  String toString() {
    final _this = this as CohortQuestion;
    return 'CohortQuestion(key: ${_this.key}, question: ${_this.question}, weekdays: ${_this.weekdays}, ruleId: ${_this.ruleId}, cohortName: ${_this.cohortName})';
  }
}
