// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rule_question.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RuleQuestion {
  /// Create a copy of RuleQuestion
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RuleQuestionCopyWith<RuleQuestion> get copyWith =>
      _$RuleQuestionCopyWithImpl<RuleQuestion>(
        this as RuleQuestion,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as RuleQuestion;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RuleQuestion &&
            (identical(other.text, _this.text) || other.text == _this.text) &&
            (identical(other.answerKind, _this.answerKind) ||
                other.answerKind == _this.answerKind) &&
            (identical(other.visibility, _this.visibility) ||
                other.visibility == _this.visibility) &&
            (identical(other.countsInPoints, _this.countsInPoints) ||
                other.countsInPoints == _this.countsInPoints));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as RuleQuestion;
    return Object.hash(
      runtimeType,
      _this.text,
      _this.answerKind,
      _this.visibility,
      _this.countsInPoints,
    );
  }

  @override
  String toString() {
    final _this = this as RuleQuestion;
    return 'RuleQuestion(text: ${_this.text}, answerKind: ${_this.answerKind}, visibility: ${_this.visibility}, countsInPoints: ${_this.countsInPoints})';
  }
}

/// @nodoc
abstract mixin class $RuleQuestionCopyWith<$Res> {
  factory $RuleQuestionCopyWith(
    RuleQuestion value,
    $Res Function(RuleQuestion) _then,
  ) = _$RuleQuestionCopyWithImpl;
  @useResult
  $Res call({
    String text,
    AnswerKind answerKind,
    AnswerVisibility visibility,
    bool countsInPoints,
  });
}

/// @nodoc
class _$RuleQuestionCopyWithImpl<$Res> implements $RuleQuestionCopyWith<$Res> {
  _$RuleQuestionCopyWithImpl(this._self, this._then);

  final RuleQuestion _self;
  final $Res Function(RuleQuestion) _then;

  /// Create a copy of RuleQuestion
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? text = null,
    Object? answerKind = null,
    Object? visibility = null,
    Object? countsInPoints = null,
  }) {
    return _then(
      RuleQuestion(
        text: null == text
            ? _self.text
            : text // ignore: cast_nullable_to_non_nullable
                  as String,
        answerKind: null == answerKind
            ? _self.answerKind
            : answerKind // ignore: cast_nullable_to_non_nullable
                  as AnswerKind,
        visibility: null == visibility
            ? _self.visibility
            : visibility // ignore: cast_nullable_to_non_nullable
                  as AnswerVisibility,
        countsInPoints: null == countsInPoints
            ? _self.countsInPoints
            : countsInPoints // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}
