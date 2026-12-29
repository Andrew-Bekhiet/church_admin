// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rule_verses.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SplitVerses {
  /// Create a copy of SplitVerses
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SplitVersesCopyWith<SplitVerses> get copyWith =>
      _$SplitVersesCopyWithImpl<SplitVerses>(this as SplitVerses, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as SplitVerses;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SplitVerses &&
            (identical(other.book, _this.book) || other.book == _this.book) &&
            (identical(other.bookName, _this.bookName) ||
                other.bookName == _this.bookName) &&
            (identical(other.chapter, _this.chapter) ||
                other.chapter == _this.chapter) &&
            (identical(other.perDay, _this.perDay) ||
                other.perDay == _this.perDay) &&
            (identical(other.startDate, _this.startDate) ||
                other.startDate == _this.startDate) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            (identical(other.remindAt, _this.remindAt) ||
                other.remindAt == _this.remindAt) &&
            (identical(other.lastDay, _this.lastDay) ||
                other.lastDay == _this.lastDay));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as SplitVerses;
    return Object.hash(
      runtimeType,
      _this.book,
      _this.bookName,
      _this.chapter,
      _this.perDay,
      _this.startDate,
      _this.message,
      _this.remindAt,
      _this.lastDay,
    );
  }

  @override
  String toString() {
    final _this = this as SplitVerses;
    return 'SplitVerses(book: ${_this.book}, bookName: ${_this.bookName}, chapter: ${_this.chapter}, perDay: ${_this.perDay}, startDate: ${_this.startDate}, message: ${_this.message}, remindAt: ${_this.remindAt}, lastDay: ${_this.lastDay})';
  }
}

/// @nodoc
abstract mixin class $SplitVersesCopyWith<$Res> {
  factory $SplitVersesCopyWith(
    SplitVerses value,
    $Res Function(SplitVerses) _then,
  ) = _$SplitVersesCopyWithImpl;
  @useResult
  $Res call({
    String book,
    int chapter,
    int perDay,
    String? bookName,
    String? startDate,
    String? message,
    String? remindAt,
    String? lastDay,
  });
}

/// @nodoc
class _$SplitVersesCopyWithImpl<$Res> implements $SplitVersesCopyWith<$Res> {
  _$SplitVersesCopyWithImpl(this._self, this._then);

  final SplitVerses _self;
  final $Res Function(SplitVerses) _then;

  /// Create a copy of SplitVerses
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? book = null,
    Object? chapter = null,
    Object? perDay = null,
    Object? bookName = freezed,
    Object? startDate = freezed,
    Object? message = freezed,
    Object? remindAt = freezed,
    Object? lastDay = freezed,
  }) {
    return _then(
      SplitVerses(
        book: null == book
            ? _self.book
            : book // ignore: cast_nullable_to_non_nullable
                  as String,
        chapter: null == chapter
            ? _self.chapter
            : chapter // ignore: cast_nullable_to_non_nullable
                  as int,
        perDay: null == perDay
            ? _self.perDay
            : perDay // ignore: cast_nullable_to_non_nullable
                  as int,
        bookName: freezed == bookName
            ? _self.bookName
            : bookName // ignore: cast_nullable_to_non_nullable
                  as String?,
        startDate: freezed == startDate
            ? _self.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as String?,
        message: freezed == message
            ? _self.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String?,
        remindAt: freezed == remindAt
            ? _self.remindAt
            : remindAt // ignore: cast_nullable_to_non_nullable
                  as String?,
        lastDay: freezed == lastDay
            ? _self.lastDay
            : lastDay // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
mixin _$DatedVerses {
  /// Create a copy of DatedVerses
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DatedVersesCopyWith<DatedVerses> get copyWith =>
      _$DatedVersesCopyWithImpl<DatedVerses>(this as DatedVerses, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as DatedVerses;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DatedVerses &&
            const DeepCollectionEquality().equals(other.days, _this.days) &&
            (identical(other.remindAt, _this.remindAt) ||
                other.remindAt == _this.remindAt) &&
            (identical(other.lastDay, _this.lastDay) ||
                other.lastDay == _this.lastDay));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as DatedVerses;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.days),
      _this.remindAt,
      _this.lastDay,
    );
  }

  @override
  String toString() {
    final _this = this as DatedVerses;
    return 'DatedVerses(days: ${_this.days}, remindAt: ${_this.remindAt}, lastDay: ${_this.lastDay})';
  }
}

/// @nodoc
abstract mixin class $DatedVersesCopyWith<$Res> {
  factory $DatedVersesCopyWith(
    DatedVerses value,
    $Res Function(DatedVerses) _then,
  ) = _$DatedVersesCopyWithImpl;
  @useResult
  $Res call({List<DatedPassage> days, String? remindAt, String? lastDay});
}

/// @nodoc
class _$DatedVersesCopyWithImpl<$Res> implements $DatedVersesCopyWith<$Res> {
  _$DatedVersesCopyWithImpl(this._self, this._then);

  final DatedVerses _self;
  final $Res Function(DatedVerses) _then;

  /// Create a copy of DatedVerses
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? days = null,
    Object? remindAt = freezed,
    Object? lastDay = freezed,
  }) {
    return _then(
      DatedVerses(
        days: null == days
            ? _self.days
            : days // ignore: cast_nullable_to_non_nullable
                  as List<DatedPassage>,
        remindAt: freezed == remindAt
            ? _self.remindAt
            : remindAt // ignore: cast_nullable_to_non_nullable
                  as String?,
        lastDay: freezed == lastDay
            ? _self.lastDay
            : lastDay // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
