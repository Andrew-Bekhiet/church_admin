// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'own_items.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$OwnItems {
  @override
  bool operator ==(Object other) {
    final _this = this as OwnItems;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is OwnItems &&
            (identical(other.isAvailable, _this.isAvailable) ||
                other.isAvailable == _this.isAvailable) &&
            (identical(other.effectiveDate, _this.effectiveDate) ||
                other.effectiveDate == _this.effectiveDate) &&
            const DeepCollectionEquality().equals(
              other.weekdays,
              _this.weekdays,
            ) &&
            const DeepCollectionEquality().equals(
              other.offeredItems,
              _this.offeredItems,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as OwnItems;
    return Object.hash(
      runtimeType,
      _this.isAvailable,
      _this.effectiveDate,
      const DeepCollectionEquality().hash(_this.weekdays),
      const DeepCollectionEquality().hash(_this.offeredItems),
    );
  }

  @override
  String toString() {
    final _this = this as OwnItems;
    return 'OwnItems(isAvailable: ${_this.isAvailable}, effectiveDate: ${_this.effectiveDate}, weekdays: ${_this.weekdays}, offeredItems: ${_this.offeredItems})';
  }
}
