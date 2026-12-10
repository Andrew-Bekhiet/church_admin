// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'core_field_error.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CoreFieldError {
  @override
  bool operator ==(Object other) {
    final _this = this as CoreFieldError;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CoreFieldError &&
            (identical(other.field, _this.field) ||
                other.field == _this.field) &&
            const DeepCollectionEquality().equals(
              other.problems,
              _this.problems,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CoreFieldError;
    return Object.hash(
      runtimeType,
      _this.field,
      const DeepCollectionEquality().hash(_this.problems),
    );
  }

  @override
  String toString() {
    final _this = this as CoreFieldError;
    return 'CoreFieldError(field: ${_this.field}, problems: ${_this.problems})';
  }
}
