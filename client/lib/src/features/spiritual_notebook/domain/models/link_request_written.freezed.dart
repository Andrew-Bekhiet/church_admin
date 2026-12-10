// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'link_request_written.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LinkRequestWritten {
  @override
  bool operator ==(Object other) {
    final _this = this as LinkRequestWritten;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LinkRequestWritten &&
            (identical(other.gender, _this.gender) ||
                other.gender == _this.gender) &&
            (identical(other.studyYear, _this.studyYear) ||
                other.studyYear == _this.studyYear) &&
            (identical(other.phone, _this.phone) ||
                other.phone == _this.phone) &&
            (identical(other.fatherPhone, _this.fatherPhone) ||
                other.fatherPhone == _this.fatherPhone) &&
            (identical(other.motherPhone, _this.motherPhone) ||
                other.motherPhone == _this.motherPhone));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LinkRequestWritten;
    return Object.hash(
      runtimeType,
      _this.gender,
      _this.studyYear,
      _this.phone,
      _this.fatherPhone,
      _this.motherPhone,
    );
  }

  @override
  String toString() {
    final _this = this as LinkRequestWritten;
    return 'LinkRequestWritten(gender: ${_this.gender}, studyYear: ${_this.studyYear}, phone: ${_this.phone}, fatherPhone: ${_this.fatherPhone}, motherPhone: ${_this.motherPhone})';
  }
}
