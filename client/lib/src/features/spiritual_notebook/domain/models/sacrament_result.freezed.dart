// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sacrament_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SacramentResult {
  @override
  bool operator ==(Object other) {
    final _this = this as SacramentResult;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SacramentResult &&
            (identical(other.kind, _this.kind) || other.kind == _this.kind) &&
            (identical(other.date, _this.date) || other.date == _this.date) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.lastConfession, _this.lastConfession) ||
                other.lastConfession == _this.lastConfession) &&
            (identical(other.lastCommunion, _this.lastCommunion) ||
                other.lastCommunion == _this.lastCommunion));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as SacramentResult;
    return Object.hash(
      runtimeType,
      _this.kind,
      _this.date,
      _this.source,
      _this.lastConfession,
      _this.lastCommunion,
    );
  }

  @override
  String toString() {
    final _this = this as SacramentResult;
    return 'SacramentResult(kind: ${_this.kind}, date: ${_this.date}, source: ${_this.source}, lastConfession: ${_this.lastConfession}, lastCommunion: ${_this.lastCommunion})';
  }
}
