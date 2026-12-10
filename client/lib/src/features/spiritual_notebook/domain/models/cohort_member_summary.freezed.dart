// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cohort_member_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CohortMemberSummary {
  @override
  bool operator ==(Object other) {
    final _this = this as CohortMemberSummary;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CohortMemberSummary &&
            (identical(other.personRef, _this.personRef) ||
                other.personRef == _this.personRef) &&
            (identical(other.linked, _this.linked) ||
                other.linked == _this.linked) &&
            (identical(other.markedToday, _this.markedToday) ||
                other.markedToday == _this.markedToday) &&
            (identical(other.completeDaysLast7, _this.completeDaysLast7) ||
                other.completeDaysLast7 == _this.completeDaysLast7) &&
            (identical(other.streak, _this.streak) ||
                other.streak == _this.streak) &&
            (identical(other.level, _this.level) ||
                other.level == _this.level) &&
            (identical(other.part, _this.part) || other.part == _this.part) &&
            (identical(other.needsEncouragement, _this.needsEncouragement) ||
                other.needsEncouragement == _this.needsEncouragement) &&
            (identical(other.treeThirstState, _this.treeThirstState) ||
                other.treeThirstState == _this.treeThirstState) &&
            (identical(other.lastCommunion, _this.lastCommunion) ||
                other.lastCommunion == _this.lastCommunion) &&
            const DeepCollectionEquality().equals(
              other.lastDays,
              _this.lastDays,
            ) &&
            (identical(other.tree, _this.tree) || other.tree == _this.tree) &&
            (identical(other.displayName, _this.displayName) ||
                other.displayName == _this.displayName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CohortMemberSummary;
    return Object.hash(
      runtimeType,
      _this.personRef,
      _this.linked,
      _this.markedToday,
      _this.completeDaysLast7,
      _this.streak,
      _this.level,
      _this.part,
      _this.needsEncouragement,
      _this.treeThirstState,
      _this.lastCommunion,
      const DeepCollectionEquality().hash(_this.lastDays),
      _this.tree,
      _this.displayName,
    );
  }

  @override
  String toString() {
    final _this = this as CohortMemberSummary;
    return 'CohortMemberSummary(personRef: ${_this.personRef}, linked: ${_this.linked}, markedToday: ${_this.markedToday}, completeDaysLast7: ${_this.completeDaysLast7}, streak: ${_this.streak}, level: ${_this.level}, part: ${_this.part}, needsEncouragement: ${_this.needsEncouragement}, treeThirstState: ${_this.treeThirstState}, lastCommunion: ${_this.lastCommunion}, lastDays: ${_this.lastDays}, tree: ${_this.tree}, displayName: ${_this.displayName})';
  }
}
