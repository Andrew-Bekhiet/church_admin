// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'program_catalog.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProgramCatalog {
  @override
  bool operator ==(Object other) {
    final _this = this as ProgramCatalog;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProgramCatalog &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.stage, _this.stage) ||
                other.stage == _this.stage) &&
            (identical(other.skin, _this.skin) || other.skin == _this.skin) &&
            (identical(other.version, _this.version) ||
                other.version == _this.version) &&
            (identical(other.versionId, _this.versionId) ||
                other.versionId == _this.versionId) &&
            const DeepCollectionEquality().equals(other.items, _this.items) &&
            (identical(other.levels, _this.levels) ||
                other.levels == _this.levels) &&
            const DeepCollectionEquality().equals(
              other.treeStages,
              _this.treeStages,
            ) &&
            (identical(other.streak, _this.streak) ||
                other.streak == _this.streak));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ProgramCatalog;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.stage,
      _this.skin,
      _this.version,
      _this.versionId,
      const DeepCollectionEquality().hash(_this.items),
      _this.levels,
      const DeepCollectionEquality().hash(_this.treeStages),
      _this.streak,
    );
  }

  @override
  String toString() {
    final _this = this as ProgramCatalog;
    return 'ProgramCatalog(id: ${_this.id}, stage: ${_this.stage}, skin: ${_this.skin}, version: ${_this.version}, versionId: ${_this.versionId}, items: ${_this.items}, levels: ${_this.levels}, treeStages: ${_this.treeStages}, streak: ${_this.streak})';
  }
}
