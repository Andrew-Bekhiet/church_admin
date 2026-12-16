// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cohort_rules.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CohortRules {
  @override
  bool operator ==(Object other) {
    final _this = this as CohortRules;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CohortRules &&
            const DeepCollectionEquality().equals(other.rules, _this.rules) &&
            const DeepCollectionEquality().equals(
              other.offered,
              _this.offered,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CohortRules;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.rules),
      const DeepCollectionEquality().hash(_this.offered),
    );
  }

  @override
  String toString() {
    final _this = this as CohortRules;
    return 'CohortRules(rules: ${_this.rules}, offered: ${_this.offered})';
  }
}
