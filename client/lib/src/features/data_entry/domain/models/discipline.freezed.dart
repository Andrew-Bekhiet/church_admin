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
            (identical(other.name, _this.name) || other.name == _this.name));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Discipline;
    return Object.hash(runtimeType, _this.id, _this.name);
  }

  @override
  String toString() {
    final _this = this as Discipline;
    return 'Discipline(id: ${_this.id}, name: ${_this.name})';
  }
}

/// @nodoc
abstract mixin class $DisciplineCopyWith<$Res> {
  factory $DisciplineCopyWith(
    Discipline value,
    $Res Function(Discipline) _then,
  ) = _$DisciplineCopyWithImpl;
  @useResult
  $Res call({String id, String name});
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
  $Res call({Object? id = null, Object? name = null}) {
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
      ),
    );
  }
}
