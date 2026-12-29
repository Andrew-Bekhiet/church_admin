// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'day_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DayItem {
  /// Create a copy of DayItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DayItemCopyWith<DayItem> get copyWith =>
      _$DayItemCopyWithImpl<DayItem>(this as DayItem, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as DayItem;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DayItem &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.target, _this.target) ||
                other.target == _this.target) &&
            (identical(other.value, _this.value) ||
                other.value == _this.value) &&
            (identical(other.core, _this.core) || other.core == _this.core) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.reading, _this.reading) ||
                other.reading == _this.reading) &&
            (identical(other.question, _this.question) ||
                other.question == _this.question) &&
            (identical(other.verses, _this.verses) ||
                other.verses == _this.verses) &&
            (identical(other.answer, _this.answer) ||
                other.answer == _this.answer) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.ownTarget, _this.ownTarget) ||
                other.ownTarget == _this.ownTarget) &&
            (identical(other.raisedBy, _this.raisedBy) ||
                other.raisedBy == _this.raisedBy));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as DayItem;
    return Object.hash(
      runtimeType,
      _this.key,
      _this.type,
      _this.target,
      _this.value,
      _this.core,
      _this.title,
      _this.reading,
      _this.question,
      _this.verses,
      _this.answer,
      _this.source,
      _this.ownTarget,
      _this.raisedBy,
    );
  }

  @override
  String toString() {
    final _this = this as DayItem;
    return 'DayItem(key: ${_this.key}, type: ${_this.type}, target: ${_this.target}, value: ${_this.value}, core: ${_this.core}, title: ${_this.title}, reading: ${_this.reading}, question: ${_this.question}, verses: ${_this.verses}, answer: ${_this.answer}, source: ${_this.source}, ownTarget: ${_this.ownTarget}, raisedBy: ${_this.raisedBy})';
  }
}

/// @nodoc
abstract mixin class $DayItemCopyWith<$Res> {
  factory $DayItemCopyWith(DayItem value, $Res Function(DayItem) _then) =
      _$DayItemCopyWithImpl;
  @useResult
  $Res call({
    String key,
    CoreItemType type,
    int target,
    int value,
    bool core,
    String? title,
    ReadingSpec? reading,
    ItemSource? source,
    int? ownTarget,
    ItemSource? raisedBy,
    RuleQuestion? question,
    DayAnswer? answer,
    DayVerses? verses,
  });

  $ReadingSpecCopyWith<$Res>? get reading;
  $RuleQuestionCopyWith<$Res>? get question;
}

/// @nodoc
class _$DayItemCopyWithImpl<$Res> implements $DayItemCopyWith<$Res> {
  _$DayItemCopyWithImpl(this._self, this._then);

  final DayItem _self;
  final $Res Function(DayItem) _then;

  /// Create a copy of DayItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? key = null,
    Object? type = null,
    Object? target = null,
    Object? value = null,
    Object? core = null,
    Object? title = freezed,
    Object? reading = freezed,
    Object? source = freezed,
    Object? ownTarget = freezed,
    Object? raisedBy = freezed,
    Object? question = freezed,
    Object? answer = freezed,
    Object? verses = freezed,
  }) {
    return _then(
      DayItem(
        key: null == key
            ? _self.key
            : key // ignore: cast_nullable_to_non_nullable
                  as String,
        type: null == type
            ? _self.type
            : type // ignore: cast_nullable_to_non_nullable
                  as CoreItemType,
        target: null == target
            ? _self.target
            : target // ignore: cast_nullable_to_non_nullable
                  as int,
        value: null == value
            ? _self.value
            : value // ignore: cast_nullable_to_non_nullable
                  as int,
        core: null == core
            ? _self.core
            : core // ignore: cast_nullable_to_non_nullable
                  as bool,
        title: freezed == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String?,
        reading: freezed == reading
            ? _self.reading
            : reading // ignore: cast_nullable_to_non_nullable
                  as ReadingSpec?,
        source: freezed == source
            ? _self.source
            : source // ignore: cast_nullable_to_non_nullable
                  as ItemSource?,
        ownTarget: freezed == ownTarget
            ? _self.ownTarget
            : ownTarget // ignore: cast_nullable_to_non_nullable
                  as int?,
        raisedBy: freezed == raisedBy
            ? _self.raisedBy
            : raisedBy // ignore: cast_nullable_to_non_nullable
                  as ItemSource?,
        question: freezed == question
            ? _self.question
            : question // ignore: cast_nullable_to_non_nullable
                  as RuleQuestion?,
        answer: freezed == answer
            ? _self.answer
            : answer // ignore: cast_nullable_to_non_nullable
                  as DayAnswer?,
        verses: freezed == verses
            ? _self.verses
            : verses // ignore: cast_nullable_to_non_nullable
                  as DayVerses?,
      ),
    );
  }

  /// Create a copy of DayItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ReadingSpecCopyWith<$Res>? get reading {
    if (_self.reading == null) {
      return null;
    }

    return $ReadingSpecCopyWith<$Res>(_self.reading!, (value) {
      return _then(_self.copyWith(reading: value));
    });
  }

  /// Create a copy of DayItem
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RuleQuestionCopyWith<$Res>? get question {
    if (_self.question == null) {
      return null;
    }

    return $RuleQuestionCopyWith<$Res>(_self.question!, (value) {
      return _then(_self.copyWith(question: value));
    });
  }
}
