import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

class FieldMetadata<T extends Object> with Equatable {
  static FieldMetadata<Object> fromJson(Json json) {
    if (json.containsKey('parentField') && json.containsKey('targetField')) {
      return RedirectingFieldMetadata.fromJson(json);
    }

    final fieldName = json['name'] as String;
    final typeName = json['parentQueryableType'] as String;

    return AdvancedQueriesMetadata().allQueryables
            .firstWhere((q) => q.name == typeName)
            .fieldsMetadataByName[fieldName] ??
        (throw ArgumentError(
          'Field $fieldName not found in type $typeName',
        ));
  }

  final Type? _type;
  final Type parentType;

  /// Saved sorts and filters store it, so it stays the Dart field name.
  final String name;
  final String graphqlName;
  final String label;
  final bool isOrderable;
  final bool isCodeOnly;

  /// The server keeps a calendar date here, not a moment.
  final bool isDateOnly;
  final Set<Operator> operators;
  final Object? Function(Object) getValue;

  Type get type => _type ?? T;

  bool get isEnabled =>
      (type != DataCheck && parentType != DataCheck) ||
      FeatureFlagsRepository.I.enableDataChecks;

  QueryableType get parentQueryableType =>
      AdvancedQueriesMetadata().allQueryablesByType[parentType]!;

  QueryableType<T>? get fieldQueryableType =>
      AdvancedQueriesMetadata().allQueryablesByType[type] as QueryableType<T>?;

  QueryableType? get referencedObjectType => switch (fieldQueryableType) {
    final QueryableType type when !type.isEnum && type.keyField != this => type,
    _ => null,
  };

  /// A related object without a value of its own to show or compare (an
  /// address, a data check) is picked through one of its own fields.
  bool get isPickedThroughSubField =>
      operators.isEmpty ||
      !(fieldQueryableType?.isSelectableAsReference ?? true);

  FieldMetadata get sortKey =>
      switch (referencedObjectType?.fieldsMetadataByName) {
        {'order': final subField} ||
        {'name': final subField} => redirectTo(subField.sortKey),
        _ => this,
      };

  @override
  List<Object?> get props => [name, label, operators];

  const FieldMetadata({
    required this.parentType,
    required this.name,
    required this.label,
    required this.getValue,
    this.isCodeOnly = false,
    this.isOrderable = true,
    this.isDateOnly = false,
    this.operators = const {},
    String? graphqlName,
    this._type,
  }) : graphqlName = graphqlName ?? name;

  Json toJson() {
    return {
      'name': name,
      'parentQueryableType': parentQueryableType.name,
    };
  }

  /// Creates a redirecting field that exposes deeply nested fields directly on parent types.
  ///
  /// **Purpose:** Flatten complex object hierarchies to improve UX by allowing direct access
  /// to nested fields without requiring users to navigate intermediate objects.
  ///
  /// **Examples:**
  /// ```dart
  /// // Direct area access on Person (Person -> Address -> Area)
  /// PersonFields.address.redirectTo(AddressFields.area)
  ///
  /// // Chained redirection for deep nesting (Person -> Address -> Area -> id)
  /// PersonFields.address.redirectTo(
  ///   AddressFields.area.redirectTo(AreaFields.id),
  ///   alias: 'areaId',
  /// )
  /// ```
  RedirectingFieldMetadata<T, U> redirectTo<U extends Object>(
    FieldMetadata<U> targetField, {
    bool isExpandable = true,
    String? alias,
    String? label,
    bool? isOrderable,
  }) => RedirectingFieldMetadata<T, U>(
    parentField: this,
    targetField: targetField,
    alias: alias,
    label: label,
    isExpandable: isExpandable,
    isOrderable: isOrderable,
  );
}
