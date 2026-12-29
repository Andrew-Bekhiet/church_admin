import 'package:church_admin/src/features/advanced_search/domain/models/field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/phone_search_field_metadata.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/redirecting_field_metadata.dart';

abstract class FieldMetadataVisitor<R> {
  const FieldMetadataVisitor();

  R visit(FieldMetadata field) => switch (field) {
    final RedirectingFieldMetadata redirectingField => visitRedirectingField(
      redirectingField,
    ),
    final PhoneSearchFieldMetadata phoneSearchField => visitPhoneSearchField(
      phoneSearchField,
    ),
    _ => visitField(field),
  };

  R visitField(FieldMetadata field);

  R visitRedirectingField(RedirectingFieldMetadata field);

  R visitPhoneSearchField(PhoneSearchFieldMetadata field);
}
