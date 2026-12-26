// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discipline.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Discipline {
  /// Create a copy of Discipline
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DisciplineCopyWith<Discipline> get copyWith =>
      _$DisciplineCopyWithImpl<Discipline>(this as Discipline, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as Discipline;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Discipline &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.qualification, _this.qualification) ||
                other.qualification == _this.qualification) &&
            (identical(other.college, _this.college) ||
                other.college == _this.college));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Discipline;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.name,
      _this.qualification,
      _this.college,
    );
  }

  @override
  String toString() {
    final _this = this as Discipline;
    return 'Discipline(id: ${_this.id}, name: ${_this.name}, qualification: ${_this.qualification}, college: ${_this.college})';
  }
}

/// @nodoc
abstract mixin class $DisciplineCopyWith<$Res> {
  factory $DisciplineCopyWith(
    Discipline value,
    $Res Function(Discipline) _then,
  ) = _$DisciplineCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String name,
    Qualification? qualification,
    College? college,
  });

  $QualificationCopyWith<$Res>? get qualification;
  $CollegeCopyWith<$Res>? get college;
}

/// @nodoc
class _$DisciplineCopyWithImpl<$Res> implements $DisciplineCopyWith<$Res> {
  _$DisciplineCopyWithImpl(this._self, this._then);

  final Discipline _self;
  final $Res Function(Discipline) _then;

  /// Create a copy of Discipline
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? qualification = freezed,
    Object? college = freezed,
  }) {
    return _then(
      Discipline(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        qualification: freezed == qualification
            ? _self.qualification
            : qualification // ignore: cast_nullable_to_non_nullable
                  as Qualification?,
        college: freezed == college
            ? _self.college
            : college // ignore: cast_nullable_to_non_nullable
                  as College?,
      ),
    );
  }

  /// Create a copy of Discipline
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $QualificationCopyWith<$Res>? get qualification {
    if (_self.qualification == null) {
      return null;
    }

    return $QualificationCopyWith<$Res>(_self.qualification!, (value) {
      return _then(_self.copyWith(qualification: value));
    });
  }

  /// Create a copy of Discipline
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CollegeCopyWith<$Res>? get college {
    if (_self.college == null) {
      return null;
    }

    return $CollegeCopyWith<$Res>(_self.college!, (value) {
      return _then(_self.copyWith(college: value));
    });
  }
}
