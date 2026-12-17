// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'reading_spec.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ReadingSpec {
  /// Create a copy of ReadingSpec
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReadingSpecCopyWith<ReadingSpec> get copyWith =>
      _$ReadingSpecCopyWithImpl<ReadingSpec>(this as ReadingSpec, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as ReadingSpec;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReadingSpec &&
            (identical(other.book, _this.book) || other.book == _this.book) &&
            (identical(other.bookName, _this.bookName) ||
                other.bookName == _this.bookName) &&
            (identical(other.fromChapter, _this.fromChapter) ||
                other.fromChapter == _this.fromChapter) &&
            (identical(other.toChapter, _this.toChapter) ||
                other.toChapter == _this.toChapter) &&
            (identical(other.startDate, _this.startDate) ||
                other.startDate == _this.startDate));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ReadingSpec;
    return Object.hash(
      runtimeType,
      _this.book,
      _this.bookName,
      _this.fromChapter,
      _this.toChapter,
      _this.startDate,
    );
  }

  @override
  String toString() {
    final _this = this as ReadingSpec;
    return 'ReadingSpec(book: ${_this.book}, bookName: ${_this.bookName}, fromChapter: ${_this.fromChapter}, toChapter: ${_this.toChapter}, startDate: ${_this.startDate})';
  }
}

/// @nodoc
abstract mixin class $ReadingSpecCopyWith<$Res> {
  factory $ReadingSpecCopyWith(
    ReadingSpec value,
    $Res Function(ReadingSpec) _then,
  ) = _$ReadingSpecCopyWithImpl;
  @useResult
  $Res call({
    String book,
    int fromChapter,
    int toChapter,
    String? bookName,
    String? startDate,
  });
}

/// @nodoc
class _$ReadingSpecCopyWithImpl<$Res> implements $ReadingSpecCopyWith<$Res> {
  _$ReadingSpecCopyWithImpl(this._self, this._then);

  final ReadingSpec _self;
  final $Res Function(ReadingSpec) _then;

  /// Create a copy of ReadingSpec
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? book = null,
    Object? fromChapter = null,
    Object? toChapter = null,
    Object? bookName = freezed,
    Object? startDate = freezed,
  }) {
    return _then(
      ReadingSpec(
        book: null == book
            ? _self.book
            : book // ignore: cast_nullable_to_non_nullable
                  as String,
        fromChapter: null == fromChapter
            ? _self.fromChapter
            : fromChapter // ignore: cast_nullable_to_non_nullable
                  as int,
        toChapter: null == toChapter
            ? _self.toChapter
            : toChapter // ignore: cast_nullable_to_non_nullable
                  as int,
        bookName: freezed == bookName
            ? _self.bookName
            : bookName // ignore: cast_nullable_to_non_nullable
                  as String?,
        startDate: freezed == startDate
            ? _self.startDate
            : startDate // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}
