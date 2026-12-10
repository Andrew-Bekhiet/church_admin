// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'program_levels_def.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProgramLevelsDef {
  @override
  bool operator ==(Object other) {
    final _this = this as ProgramLevelsDef;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProgramLevelsDef &&
            (identical(other.count, _this.count) ||
                other.count == _this.count) &&
            (identical(other.partsPerLevel, _this.partsPerLevel) ||
                other.partsPerLevel == _this.partsPerLevel) &&
            (identical(other.daysPerPart, _this.daysPerPart) ||
                other.daysPerPart == _this.daysPerPart) &&
            const DeepCollectionEquality().equals(other.names, _this.names));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ProgramLevelsDef;
    return Object.hash(
      runtimeType,
      _this.count,
      _this.partsPerLevel,
      _this.daysPerPart,
      const DeepCollectionEquality().hash(_this.names),
    );
  }

  @override
  String toString() {
    final _this = this as ProgramLevelsDef;
    return 'ProgramLevelsDef(count: ${_this.count}, partsPerLevel: ${_this.partsPerLevel}, daysPerPart: ${_this.daysPerPart}, names: ${_this.names})';
  }
}
