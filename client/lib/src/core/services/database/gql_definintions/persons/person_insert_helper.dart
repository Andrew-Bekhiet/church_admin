import 'package:church_admin/src/core/graphql/__generated__/schema.graphql.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/persons/__generated__/mutations.gql.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_requests.dart';

class PersonInsertHelper {
  final Person newPerson;

  List<Input_ContactsInsertInput> get _existingFamilyContacts =>
      switch (newPerson.family) {
        Family(:final id) =>
          newPerson.familyContacts
              .map((f) => f.toInsertInput(familyId: id))
              .toList(),
        null => const [],
      };

  Variables_Mutation_insertPerson get variables =>
      Variables_Mutation_insertPerson(
        newPerson: newPerson.toInsertInput(),
        familyContacts: _existingFamilyContacts,
        insertFamilyContacts: _existingFamilyContacts.isNotEmpty,
      );

  PersonInsertHelper({required this.newPerson});
}
