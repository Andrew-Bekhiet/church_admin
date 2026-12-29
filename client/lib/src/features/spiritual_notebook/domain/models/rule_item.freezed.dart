// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rule_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RuleItem {
  /// Create a copy of RuleItem
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RuleItemCopyWith<RuleItem> get copyWith =>
      _$RuleItemCopyWithImpl<RuleItem>(this as RuleItem, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as RuleItem;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RuleItem &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.type, _this.type) || other.type == _this.type) &&
            (identical(other.target, _this.target) ||
                other.target == _this.target) &&
            (identical(other.core, _this.core) || other.core == _this.core) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.reading, _this.reading) ||
                other.reading == _this.reading) &&
            (identical(other.question, _this.question) ||
                other.question == _this.question) &&
            (identical(other.verses, _this.verses) ||
                other.verses == _this.verses) &&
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
    final _this = this as RuleItem;
    return Object.hash(
      runtimeType,
      _this.key,
      _this.type,
      _this.target,
      _this.core,
      _this.title,
      _this.reading,
      _this.question,
      _this.verses,
      _this.source,
      _this.ownTarget,
      _this.raisedBy,
    );
  }

  @override
  String toString() {
    final _this = this as RuleItem;
    return 'RuleItem(key: ${_this.key}, type: ${_this.type}, target: ${_this.target}, core: ${_this.core}, title: ${_this.title}, reading: ${_this.reading}, question: ${_this.question}, verses: ${_this.verses}, source: ${_this.source}, ownTarget: ${_this.ownTarget}, raisedBy: ${_this.raisedBy})';
  }
}

/// @nodoc
abstract mixin class $RuleItemCopyWith<$Res> {
  factory $RuleItemCopyWith(RuleItem value, $Res Function(RuleItem) _then) =
      _$RuleItemCopyWithImpl;
  @useResult
  $Res call({
    String key,
    CoreItemType type,
    int target,
    bool core,
    String? title,
    ReadingSpec? reading,
    ItemSource? source,
    int? ownTarget,
    ItemSource? raisedBy,
    RuleQuestion? question,
    RuleVerses? verses,
  });

  $ReadingSpecCopyWith<$Res>? get reading;
  $RuleQuestionCopyWith<$Res>? get question;
}

/// @nodoc
class _$RuleItemCopyWithImpl<$Res> implements $RuleItemCopyWith<$Res> {
  _$RuleItemCopyWithImpl(this._self, this._then);

  final RuleItem _self;
  final $Res Function(RuleItem) _then;

  /// Create a copy of RuleItem
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? key = null,
    Object? type = null,
    Object? target = null,
    Object? core = null,
    Object? title = freezed,
    Object? reading = freezed,
    Object? source = freezed,
    Object? ownTarget = freezed,
    Object? raisedBy = freezed,
    Object? question = freezed,
    Object? verses = freezed,
  }) {
    return _then(
      RuleItem(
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
        verses: freezed == verses
            ? _self.verses
            : verses // ignore: cast_nullable_to_non_nullable
                  as RuleVerses?,
      ),
    );
  }

  /// Create a copy of RuleItem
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

  /// Create a copy of RuleItem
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
