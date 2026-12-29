// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'book_verse_counts.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BookVerseCounts {
  @override
  bool operator ==(Object other) {
    final _this = this as BookVerseCounts;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is BookVerseCounts &&
            (identical(other.code, _this.code) || other.code == _this.code) &&
            const DeepCollectionEquality().equals(
              other.verseCounts,
              _this.verseCounts,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as BookVerseCounts;
    return Object.hash(
      runtimeType,
      _this.code,
      const DeepCollectionEquality().hash(_this.verseCounts),
    );
  }

  @override
  String toString() {
    final _this = this as BookVerseCounts;
    return 'BookVerseCounts(code: ${_this.code}, verseCounts: ${_this.verseCounts})';
  }
}
