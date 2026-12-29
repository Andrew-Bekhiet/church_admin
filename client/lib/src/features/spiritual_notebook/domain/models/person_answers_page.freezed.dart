// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'person_answers_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PersonAnswersPage {
  @override
  bool operator ==(Object other) {
    final _this = this as PersonAnswersPage;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PersonAnswersPage &&
            const DeepCollectionEquality().equals(other.items, _this.items) &&
            (identical(other.nextCursor, _this.nextCursor) ||
                other.nextCursor == _this.nextCursor));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PersonAnswersPage;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.items),
      _this.nextCursor,
    );
  }

  @override
  String toString() {
    final _this = this as PersonAnswersPage;
    return 'PersonAnswersPage(items: ${_this.items}, nextCursor: ${_this.nextCursor})';
  }
}
