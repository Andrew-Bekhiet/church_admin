// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'inbox_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InboxItem {
  @override
  bool operator ==(Object other) {
    final _this = this as InboxItem;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is InboxItem &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.kind, _this.kind) || other.kind == _this.kind) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.body, _this.body) || other.body == _this.body) &&
            const DeepCollectionEquality().equals(other.data, _this.data) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.readAt, _this.readAt) ||
                other.readAt == _this.readAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as InboxItem;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.kind,
      _this.title,
      _this.body,
      const DeepCollectionEquality().hash(_this.data),
      _this.createdAt,
      _this.readAt,
    );
  }

  @override
  String toString() {
    final _this = this as InboxItem;
    return 'InboxItem(id: ${_this.id}, kind: ${_this.kind}, title: ${_this.title}, body: ${_this.body}, data: ${_this.data}, createdAt: ${_this.createdAt}, readAt: ${_this.readAt})';
  }
}
