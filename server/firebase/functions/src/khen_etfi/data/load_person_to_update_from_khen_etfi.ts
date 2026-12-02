import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { FATHER_PERSON_TYPE_NAME, MOTHER_PERSON_TYPE_NAME } from "../domain/khen_etfi_person";
import { OwnedContact, Parent, PersonToUpdate } from "../domain/khen_etfi_person_update";

const PARENT_BY_PERSON_TYPE_NAME: ReadonlyMap<string, Parent> = new Map([
  [FATHER_PERSON_TYPE_NAME, "father"],
  [MOTHER_PERSON_TYPE_NAME, "mother"],
]);

interface FamilyAdminContactRow extends OwnedContact {
  personType: { name: string };
}

interface ParentPersonRow {
  id: string;
  personType: { name: string };
}

interface FamilyParents {
  parentContacts: Record<Parent, OwnedContact[]>;
  parentPersonIds: Record<Parent, string[]>;
}

export async function loadPersonToUpdateFromKhenEtfi(
  personId: string,
): Promise<PersonToUpdate | null> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiPersonToUpdate($personId: uuid!, $parentTypeNames: [String!]!) {
          personsByPk(id: $personId) {
            id
            familyId
            deletedAt
            contacts(where: { isMainPhone: { _eq: true } }) {
              id
              phone
              isMainPhone
              createdAt
            }
          }
          personTypes(where: { name: { _in: $parentTypeNames } }) {
            id
            name
          }
        }
      `,
      variables: { personId, parentTypeNames: [...PARENT_BY_PERSON_TYPE_NAME.keys()] },
      operationName: "khenEtfiPersonToUpdate",
    }),
  );
  const person = data["personsByPk"];

  if (!person || person.deletedAt !== null) return null;

  const parentPersonTypeIds: Record<Parent, string | null> = { father: null, mother: null };

  for (const { id, name } of data["personTypes"] as { id: string; name: string }[]) {
    parentPersonTypeIds[PARENT_BY_PERSON_TYPE_NAME.get(name)!] = id;
  }

  return {
    id: person.id,
    familyId: person.familyId,
    mainOwnContact: person.contacts[0] ?? null,
    ...await familyParentsOf(person.id, person.familyId),
    parentPersonTypeIds,
  };
}

async function familyParentsOf(
  personId: string,
  familyId: string | null,
): Promise<FamilyParents> {
  const parents: FamilyParents = {
    parentContacts: { father: [], mother: [] },
    parentPersonIds: { father: [], mother: [] },
  };

  if (familyId === null) return parents;

  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiFamilyParentsToUpdate(
          $personId: uuid!
          $familyId: uuid!
          $parentTypeNames: [String!]!
        ) {
          resolvedContacts(
            where: {
              effectiveFamilyId: { _eq: $familyId }
              personType: { isFamilyAdmin: { _eq: true } }
              _or: [
                { personId: { _isNull: true } }
                { personId: { _neq: $personId } }
              ]
            }
          ) {
            id
            phone
            isMainPhone
            createdAt
            personId
            familyId
            personTypeId
            personType {
              name
            }
          }
          persons(
            where: {
              familyId: { _eq: $familyId }
              id: { _neq: $personId }
              deletedAt: { _isNull: true }
              personType: { name: { _in: $parentTypeNames } }
            }
            orderBy: { id: ASC }
          ) {
            id
            personType {
              name
            }
          }
        }
      `,
      variables: { personId, familyId, parentTypeNames: [...PARENT_BY_PERSON_TYPE_NAME.keys()] },
      operationName: "khenEtfiFamilyParentsToUpdate",
    }),
  );

  for (const { personType, ...contact } of data["resolvedContacts"] as FamilyAdminContactRow[]) {
    const parent = PARENT_BY_PERSON_TYPE_NAME.get(personType.name);

    if (parent) parents.parentContacts[parent].push(contact);
  }

  for (const { id, personType } of data["persons"] as ParentPersonRow[]) {
    parents.parentPersonIds[PARENT_BY_PERSON_TYPE_NAME.get(personType.name)!].push(id);
  }

  return parents;
}
