// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'dated_passage.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DatedPassage {
  /// Create a copy of DatedPassage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DatedPassageCopyWith<DatedPassage> get copyWith =>
      _$DatedPassageCopyWithImpl<DatedPassage>(
        this as DatedPassage,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as DatedPassage;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DatedPassage &&
            (identical(other.date, _this.date) || other.date == _this.date) &&
            (identical(other.book, _this.book) || other.book == _this.book) &&
            (identical(other.bookName, _this.bookName) ||
                other.bookName == _this.bookName) &&
            (identical(other.chapter, _this.chapter) ||
                other.chapter == _this.chapter) &&
            (identical(other.fromVerse, _this.fromVerse) ||
                other.fromVerse == _this.fromVerse) &&
            (identical(other.toVerse, _this.toVerse) ||
                other.toVerse == _this.toVerse) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as DatedPassage;
    return Object.hash(
      runtimeType,
      _this.date,
      _this.book,
      _this.bookName,
      _this.chapter,
      _this.fromVerse,
      _this.toVerse,
      _this.message,
    );
  }

  @override
  String toString() {
    final _this = this as DatedPassage;
    return 'DatedPassage(date: ${_this.date}, book: ${_this.book}, bookName: ${_this.bookName}, chapter: ${_this.chapter}, fromVerse: ${_this.fromVerse}, toVerse: ${_this.toVerse}, message: ${_this.message})';
  }
}

/// @nodoc
abstract mixin class $DatedPassageCopyWith<$Res> {
  factory $DatedPassageCopyWith(
    DatedPassage value,
    $Res Function(DatedPassage) _then,
  ) = _$DatedPassageCopyWithImpl;
  @useResult
  $Res call({
    String date,
    String book,
    int chapter,
    int fromVerse,
    int toVerse,
    String? bookName,
    String? message,
  });
}

/// @nodoc
class _$DatedPassageCopyWithImpl<$Res> implements $DatedPassageCopyWith<$Res> {
  _$DatedPassageCopyWithImpl(this._self, this._then);

  final DatedPassage _self;
  final $Res Function(DatedPassage) _then;

  /// Create a copy of DatedPassage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
    Object? book = null,
    Object? chapter = null,
    Object? fromVerse = null,
    Object? toVerse = null,
    Object? bookName = freezed,
    Object? message = freezed,
  }) {
    return _then(
      DatedPassage(
        date: null == date
            ? _self.date
            : date // ignore: cast_nullable_to_non_nullable
                  as String,
        book: null == book
            ? _self.book
            : book // ignore: cast_nullable_to_non_nullable
                  as String,
        chapter: null == chapter
            ? _self.chapter
            : chapter // ignore: cast_nullable_to_non_nullable
                  as int,
        fromVerse: null == fromVerse
            ? _self.fromVerse
            : fromVerse // ignore: cast_nullable_to_non_nullable
                  as int,
        toVerse: null == toVerse
            ? _self.toVerse
            : toVerse // ignore: cast_nullable_to_non_nullable
                  as int,
        bookName: freezed == bookName
            ? _self.bookName
            : bookName // ignore: cast_nullable_to_non_nullable
                  as String?,
        message: freezed == message
            ? _self.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
