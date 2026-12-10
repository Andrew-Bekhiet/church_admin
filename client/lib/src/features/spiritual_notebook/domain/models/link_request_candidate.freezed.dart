// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'link_request_candidate.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LinkRequestCandidate {
  @override
  bool operator ==(Object other) {
    final _this = this as LinkRequestCandidate;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LinkRequestCandidate &&
            (identical(other.personRef, _this.personRef) ||
                other.personRef == _this.personRef) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.birthDate, _this.birthDate) ||
                other.birthDate == _this.birthDate) &&
            (identical(other.phoneMatches, _this.phoneMatches) ||
                other.phoneMatches == _this.phoneMatches));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LinkRequestCandidate;
    return Object.hash(
      runtimeType,
      _this.personRef,
      _this.name,
      _this.birthDate,
      _this.phoneMatches,
    );
  }

  @override
  String toString() {
    final _this = this as LinkRequestCandidate;
    return 'LinkRequestCandidate(personRef: ${_this.personRef}, name: ${_this.name}, birthDate: ${_this.birthDate}, phoneMatches: ${_this.phoneMatches})';
  }
}
