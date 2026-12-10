// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'link_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LinkRequest {
  @override
  bool operator ==(Object other) {
    final _this = this as LinkRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LinkRequest &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.state, _this.state) ||
                other.state == _this.state) &&
            (identical(other.tier, _this.tier) || other.tier == _this.tier) &&
            (identical(other.twin, _this.twin) || other.twin == _this.twin) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.typedName, _this.typedName) ||
                other.typedName == _this.typedName) &&
            (identical(other.typedBirthDate, _this.typedBirthDate) ||
                other.typedBirthDate == _this.typedBirthDate) &&
            const DeepCollectionEquality().equals(other.held, _this.held) &&
            (identical(other.written, _this.written) ||
                other.written == _this.written) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LinkRequest;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.state,
      _this.tier,
      _this.twin,
      _this.source,
      _this.typedName,
      _this.typedBirthDate,
      const DeepCollectionEquality().hash(_this.held),
      _this.written,
      _this.createdAt,
    );
  }

  @override
  String toString() {
    final _this = this as LinkRequest;
    return 'LinkRequest(id: ${_this.id}, state: ${_this.state}, tier: ${_this.tier}, twin: ${_this.twin}, source: ${_this.source}, typedName: ${_this.typedName}, typedBirthDate: ${_this.typedBirthDate}, held: ${_this.held}, written: ${_this.written}, createdAt: ${_this.createdAt})';
  }
}
