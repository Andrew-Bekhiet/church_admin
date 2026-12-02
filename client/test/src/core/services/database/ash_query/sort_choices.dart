import 'package:church_admin/church_admin.dart';

/// The sorts a list's arrangement offers: each orderable field, and for a
/// related object picked through one of its own fields (an address, a data
/// check), each of those fields instead.
///
/// Related values without a key field (latest records, history aggregates)
/// stay whole, as the check had them: their sub-fields reach sorts the server
/// lacks (`lastAttendance.user`, ENG-292) and history aggregate sorts, a
/// separate gap.
Iterable<FieldMetadata> sortChoicesOf(QueryableType queryable) sync* {
  for (final field in queryable.fieldsMetadata.where((f) => f.isOrderable)) {
    if (field.referencedObjectType case final type?
        when type.keyField != null && field.isPickedThroughSubField) {
      yield* type.orderableFields.map(field.redirectTo);
    } else {
      yield field;
    }
  }
}
