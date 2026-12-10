// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'encouragement_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EncouragementResult {
  @override
  bool operator ==(Object other) {
    final _this = this as EncouragementResult;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is EncouragementResult &&
            const DeepCollectionEquality().equals(other.sent, _this.sent) &&
            const DeepCollectionEquality().equals(
              other.skippedReasons,
              _this.skippedReasons,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as EncouragementResult;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.sent),
      const DeepCollectionEquality().hash(_this.skippedReasons),
    );
  }

  @override
  String toString() {
    final _this = this as EncouragementResult;
    return 'EncouragementResult(sent: ${_this.sent}, skippedReasons: ${_this.skippedReasons})';
  }
}
