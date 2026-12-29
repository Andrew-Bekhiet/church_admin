// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stored_answer_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StoredAnswerDraft {
  @override
  bool operator ==(Object other) {
    final _this = this as StoredAnswerDraft;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StoredAnswerDraft &&
            (identical(other.draft, _this.draft) ||
                other.draft == _this.draft) &&
            (identical(other.base, _this.base) || other.base == _this.base) &&
            (identical(other.seen, _this.seen) || other.seen == _this.seen));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as StoredAnswerDraft;
    return Object.hash(runtimeType, _this.draft, _this.base, _this.seen);
  }
}
