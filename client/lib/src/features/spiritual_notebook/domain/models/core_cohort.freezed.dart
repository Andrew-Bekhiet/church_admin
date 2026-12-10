// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'core_cohort.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CoreCohort {
  @override
  bool operator ==(Object other) {
    final _this = this as CoreCohort;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CoreCohort &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.ref, _this.ref) || other.ref == _this.ref) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.kind, _this.kind) || other.kind == _this.kind) &&
            (identical(other.parentRef, _this.parentRef) ||
                other.parentRef == _this.parentRef) &&
            (identical(other.studyYear, _this.studyYear) ||
                other.studyYear == _this.studyYear) &&
            (identical(other.deleted, _this.deleted) ||
                other.deleted == _this.deleted) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.canSetRule, _this.canSetRule) ||
                other.canSetRule == _this.canSetRule) &&
            (identical(other.canSetServantsRule, _this.canSetServantsRule) ||
                other.canSetServantsRule == _this.canSetServantsRule));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CoreCohort;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.ref,
      _this.name,
      _this.kind,
      _this.parentRef,
      _this.studyYear,
      _this.deleted,
      _this.updatedAt,
      _this.canSetRule,
      _this.canSetServantsRule,
    );
  }

  @override
  String toString() {
    final _this = this as CoreCohort;
    return 'CoreCohort(id: ${_this.id}, ref: ${_this.ref}, name: ${_this.name}, kind: ${_this.kind}, parentRef: ${_this.parentRef}, studyYear: ${_this.studyYear}, deleted: ${_this.deleted}, updatedAt: ${_this.updatedAt}, canSetRule: ${_this.canSetRule}, canSetServantsRule: ${_this.canSetServantsRule})';
  }
}
