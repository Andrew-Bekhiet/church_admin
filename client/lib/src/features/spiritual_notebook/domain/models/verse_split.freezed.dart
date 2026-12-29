// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'verse_split.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VerseSplit {
  @override
  bool operator ==(Object other) {
    final _this = this as VerseSplit;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is VerseSplit &&
            (identical(other.verseCount, _this.verseCount) ||
                other.verseCount == _this.verseCount) &&
            (identical(other.lastDay, _this.lastDay) ||
                other.lastDay == _this.lastDay) &&
            const DeepCollectionEquality().equals(other.days, _this.days));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as VerseSplit;
    return Object.hash(
      runtimeType,
      _this.verseCount,
      _this.lastDay,
      const DeepCollectionEquality().hash(_this.days),
    );
  }

  @override
  String toString() {
    final _this = this as VerseSplit;
    return 'VerseSplit(verseCount: ${_this.verseCount}, lastDay: ${_this.lastDay}, days: ${_this.days})';
  }
}
