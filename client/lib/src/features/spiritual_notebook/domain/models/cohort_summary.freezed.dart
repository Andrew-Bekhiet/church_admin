// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cohort_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CohortSummary {
  @override
  bool operator ==(Object other) {
    final _this = this as CohortSummary;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CohortSummary &&
            (identical(other.cohortId, _this.cohortId) ||
                other.cohortId == _this.cohortId) &&
            (identical(other.day, _this.day) || other.day == _this.day) &&
            const DeepCollectionEquality().equals(other.items, _this.items));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CohortSummary;
    return Object.hash(
      runtimeType,
      _this.cohortId,
      _this.day,
      const DeepCollectionEquality().hash(_this.items),
    );
  }

  @override
  String toString() {
    final _this = this as CohortSummary;
    return 'CohortSummary(cohortId: ${_this.cohortId}, day: ${_this.day}, items: ${_this.items})';
  }
}
