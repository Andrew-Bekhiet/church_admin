// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_view.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DayView {
  @override
  bool operator ==(Object other) {
    final _this = this as DayView;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DayView &&
            (identical(other.day, _this.day) || other.day == _this.day) &&
            (identical(other.editable, _this.editable) ||
                other.editable == _this.editable) &&
            const DeepCollectionEquality().equals(other.items, _this.items) &&
            (identical(other.complete, _this.complete) ||
                other.complete == _this.complete) &&
            (identical(other.progress, _this.progress) ||
                other.progress == _this.progress));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as DayView;
    return Object.hash(
      runtimeType,
      _this.day,
      _this.editable,
      const DeepCollectionEquality().hash(_this.items),
      _this.complete,
      _this.progress,
    );
  }

  @override
  String toString() {
    final _this = this as DayView;
    return 'DayView(day: ${_this.day}, editable: ${_this.editable}, items: ${_this.items}, complete: ${_this.complete}, progress: ${_this.progress})';
  }
}
