import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/diff.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/families/__generated__/mutations.gql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/helpers.dart';
import 'package:church_admin/src/core/services/database/iterable_difference_result.dart';
import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact_changes.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/id.dart';
import 'package:church_admin/src/features/data_entry/domain/object_edit/object_update_not_saved_exception.dart';
import 'package:collection/collection.dart';
import 'package:uuid/enums.dart';
import 'package:uuid/uuid.dart' show UuidValue;

class FamilyUpdateHelper {
  final Family newFamily;
  final Family oldFamily;

  final Map<String, dynamic> _familyDelta;

  late final IterableDifferenceResult<ID> _childrenDiff = _getDifferenceUsing(
    (p) => p.children,
  );
  late final IterableDifferenceResult<ID> _parentsDiff = _getDifferenceUsing(
    (p) => p.parents,
  );

  late final PhoneContactChanges _contactChanges = PhoneContactChanges.between(
    initialFamily: oldFamily.contacts,
    desiredFamily: newFamily.contacts,
  );

  bool get _updateFamily => _familyDelta.keys.any((k) => k != 'contacts');

  List<Input_ContactsInsertInput> get _newContacts => _contactChanges
      .familyInserts
      .map((f) => f.toInsertInput(familyId: newFamily.id))
      .toList();

  bool get _insertRelatedFamilies =>
      _childrenDiff.added.isNotEmpty || _parentsDiff.added.isNotEmpty;
  bool get _deleteRelatedFamilies =>
      _childrenDiff.removed.isNotEmpty || _parentsDiff.removed.isNotEmpty;

  List<UuidValue> get _deleteChildren =>
      _childrenDiff.removed.map((s) => s.id.toUuid()).toList();
  List<UuidValue> get _deleteParents =>
      _parentsDiff.removed.map((s) => s.id.toUuid()).toList();

  List<Input_FamiliesFamiliesInsertInput> get _addRelatedFamilies => [
    ..._childrenDiff.added.map(
      (e) => Input_FamiliesFamiliesInsertInput(
        parentFamilyId: newFamily.id.toUuid(),
        childFamilyId: e.id.toUuid(),
      ),
    ),
    ..._parentsDiff.added.map(
      (e) => Input_FamiliesFamiliesInsertInput(
        parentFamilyId: e.id.toUuid(),
        childFamilyId: newFamily.id.toUuid(),
      ),
    ),
  ];

  Variables_Mutation_updateFamily get variables =>
      Variables_Mutation_updateFamily(
        familyId: newFamily.id.toUuid(),
        newFamily: newFamily.toUpdateInput(oldFamily),
        updateFamily: _updateFamily,
        addressId: newFamily.address?.id?.toUuid() ?? Namespace.nil.uuidValue,
        newAddress: newFamily.address?.toUpdateInput(
          oldFamily.address ??
              (throw ObjectUpdateNotSavedException(newFamily.id)),
        ),
        updateAddress: newFamily.address != oldFamily.address,
        addRelatedFamilies: _addRelatedFamilies,
        insertRelatedFamilies: _insertRelatedFamilies,
        deleteRelatedFamilies: _deleteRelatedFamilies,
        deleteChildren: _deleteChildren,
        deleteParents: _deleteParents,
        insertFatherVisitHistory:
            newFamily.lastFatherVisit != oldFamily.lastFatherVisit,
        insertVisitHistory: newFamily.lastVisit != oldFamily.lastVisit,
        lastFatherVisit: newFamily.lastFatherVisit?.time,
        lastVisit: newFamily.lastVisit?.time,
        deletedContactIds: _contactChanges.deletedIds
            .map((id) => id.toUuid())
            .toList(),
        contactUpdates: _contactChanges.updates
            .map((c) => c.toUpdates())
            .toList(),
        newContacts: _newContacts,
        deleteContacts: _contactChanges.deletedIds.isNotEmpty,
        updateContactsMany: _contactChanges.updates.isNotEmpty,
        insertContacts: _newContacts.isNotEmpty,
      );

  FamilyUpdateHelper({required this.newFamily, required this.oldFamily})
    : _familyDelta = computeObjectDelta(
        newFamily.toJson(),
        oldFamily.toJson(),
      );

  IterableDifferenceResult<ID> _getDifferenceUsing(
    Iterable<ID>? Function(Family) selector,
  ) {
    return diff(
      EqualitySet<ID>.from(idEquality, selector(oldFamily) ?? []),
      EqualitySet<ID>.from(idEquality, selector(newFamily) ?? []),
    );
  }
}
