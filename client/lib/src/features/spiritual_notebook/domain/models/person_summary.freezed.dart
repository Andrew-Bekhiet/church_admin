// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'person_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PersonSummary {
  /// Create a copy of PersonSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PersonSummaryCopyWith<PersonSummary> get copyWith =>
      _$PersonSummaryCopyWithImpl<PersonSummary>(
        this as PersonSummary,
        _$identity,
      );

  @override
  bool operator ==(Object other) {
    final _this = this as PersonSummary;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PersonSummary &&
            (identical(other.personRef, _this.personRef) ||
                other.personRef == _this.personRef) &&
            (identical(other.linked, _this.linked) ||
                other.linked == _this.linked) &&
            (identical(other.stage, _this.stage) ||
                other.stage == _this.stage) &&
            (identical(other.level, _this.level) ||
                other.level == _this.level) &&
            (identical(other.part, _this.part) || other.part == _this.part) &&
            (identical(other.streak, _this.streak) ||
                other.streak == _this.streak) &&
            (identical(other.longestStreak, _this.longestStreak) ||
                other.longestStreak == _this.longestStreak) &&
            (identical(other.tree, _this.tree) || other.tree == _this.tree) &&
            (identical(other.completeDaysLast7, _this.completeDaysLast7) ||
                other.completeDaysLast7 == _this.completeDaysLast7) &&
            (identical(
                  other.recentMonthCompleteDays,
                  _this.recentMonthCompleteDays,
                ) ||
                other.recentMonthCompleteDays ==
                    _this.recentMonthCompleteDays) &&
            (identical(other.medals, _this.medals) ||
                other.medals == _this.medals) &&
            (identical(other.lastConfession, _this.lastConfession) ||
                other.lastConfession == _this.lastConfession) &&
            (identical(other.lastCommunion, _this.lastCommunion) ||
                other.lastCommunion == _this.lastCommunion) &&
            (identical(other.needsEncouragement, _this.needsEncouragement) ||
                other.needsEncouragement == _this.needsEncouragement) &&
            (identical(other.contact, _this.contact) ||
                other.contact == _this.contact));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PersonSummary;
    return Object.hash(
      runtimeType,
      _this.personRef,
      _this.linked,
      _this.stage,
      _this.level,
      _this.part,
      _this.streak,
      _this.longestStreak,
      _this.tree,
      _this.completeDaysLast7,
      _this.recentMonthCompleteDays,
      _this.medals,
      _this.lastConfession,
      _this.lastCommunion,
      _this.needsEncouragement,
      _this.contact,
    );
  }

  @override
  String toString() {
    final _this = this as PersonSummary;
    return 'PersonSummary(personRef: ${_this.personRef}, linked: ${_this.linked}, stage: ${_this.stage}, level: ${_this.level}, part: ${_this.part}, streak: ${_this.streak}, longestStreak: ${_this.longestStreak}, tree: ${_this.tree}, completeDaysLast7: ${_this.completeDaysLast7}, recentMonthCompleteDays: ${_this.recentMonthCompleteDays}, medals: ${_this.medals}, lastConfession: ${_this.lastConfession}, lastCommunion: ${_this.lastCommunion}, needsEncouragement: ${_this.needsEncouragement}, contact: ${_this.contact})';
  }
}

/// @nodoc
abstract mixin class $PersonSummaryCopyWith<$Res> {
  factory $PersonSummaryCopyWith(
    PersonSummary value,
    $Res Function(PersonSummary) _then,
  ) = _$PersonSummaryCopyWithImpl;
  @useResult
  $Res call({
    String personRef,
    bool linked,
    bool needsEncouragement,
    String? stage,
    int? level,
    int? part,
    int? streak,
    int? longestStreak,
    TreeSnapshot? tree,
    int? completeDaysLast7,
    int? recentMonthCompleteDays,
    int? medals,
    String? lastConfession,
    String? lastCommunion,
    PersonContact? contact,
  });
}

/// @nodoc
class _$PersonSummaryCopyWithImpl<$Res>
    implements $PersonSummaryCopyWith<$Res> {
  _$PersonSummaryCopyWithImpl(this._self, this._then);

  final PersonSummary _self;
  final $Res Function(PersonSummary) _then;

  /// Create a copy of PersonSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? personRef = null,
    Object? linked = null,
    Object? needsEncouragement = null,
    Object? stage = freezed,
    Object? level = freezed,
    Object? part = freezed,
    Object? streak = freezed,
    Object? longestStreak = freezed,
    Object? tree = freezed,
    Object? completeDaysLast7 = freezed,
    Object? recentMonthCompleteDays = freezed,
    Object? medals = freezed,
    Object? lastConfession = freezed,
    Object? lastCommunion = freezed,
    Object? contact = freezed,
  }) {
    return _then(
      PersonSummary(
        personRef: null == personRef
            ? _self.personRef
            : personRef // ignore: cast_nullable_to_non_nullable
                  as String,
        linked: null == linked
            ? _self.linked
            : linked // ignore: cast_nullable_to_non_nullable
                  as bool,
        needsEncouragement: null == needsEncouragement
            ? _self.needsEncouragement
            : needsEncouragement // ignore: cast_nullable_to_non_nullable
                  as bool,
        stage: freezed == stage
            ? _self.stage
            : stage // ignore: cast_nullable_to_non_nullable
                  as String?,
        level: freezed == level
            ? _self.level
            : level // ignore: cast_nullable_to_non_nullable
                  as int?,
        part: freezed == part
            ? _self.part
            : part // ignore: cast_nullable_to_non_nullable
                  as int?,
        streak: freezed == streak
            ? _self.streak
            : streak // ignore: cast_nullable_to_non_nullable
                  as int?,
        longestStreak: freezed == longestStreak
            ? _self.longestStreak
            : longestStreak // ignore: cast_nullable_to_non_nullable
                  as int?,
        tree: freezed == tree
            ? _self.tree
            : tree // ignore: cast_nullable_to_non_nullable
                  as TreeSnapshot?,
        completeDaysLast7: freezed == completeDaysLast7
            ? _self.completeDaysLast7
            : completeDaysLast7 // ignore: cast_nullable_to_non_nullable
                  as int?,
        recentMonthCompleteDays: freezed == recentMonthCompleteDays
            ? _self.recentMonthCompleteDays
            : recentMonthCompleteDays // ignore: cast_nullable_to_non_nullable
                  as int?,
        medals: freezed == medals
            ? _self.medals
            : medals // ignore: cast_nullable_to_non_nullable
                  as int?,
        lastConfession: freezed == lastConfession
            ? _self.lastConfession
            : lastConfession // ignore: cast_nullable_to_non_nullable
                  as String?,
        lastCommunion: freezed == lastCommunion
            ? _self.lastCommunion
            : lastCommunion // ignore: cast_nullable_to_non_nullable
                  as String?,
        contact: freezed == contact
            ? _self.contact
            : contact // ignore: cast_nullable_to_non_nullable
                  as PersonContact?,
      ),
    );
  }
}
