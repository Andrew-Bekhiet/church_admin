import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import {
  KhenEtfiContact,
  KhenEtfiFamilyAdminContact,
  KhenEtfiPersonContacts,
  KhenEtfiPersonFields,
} from "../domain/khen_etfi_person";

interface ContactRow {
  id: string;
  phone: string;
  isMainPhone: boolean;
  createdAt: string;
}

interface FamilyAdminContactRow extends ContactRow {
  personType: { name: string };
}

export async function loadKhenEtfiPersonFields(
  personId: string,
): Promise<KhenEtfiPersonFields | null> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiPersonFields($personId: uuid!) {
          personsByPk(id: $personId) {
            id
            name
            gender
            birthdate
            studyYearId
            familyId
            personType {
              isFamilyAdmin
            }
            deletedAt
          }
        }
      `,
      variables: { personId },
      operationName: "khenEtfiPersonFields",
    }),
  );
  const person = data["personsByPk"];

  if (!person) return null;

  return {
    id: person.id,
    name: person.name,
    gender: person.gender,
    birthdate: person.birthdate,
    studyYear: person.studyYearId,
    familyId: person.familyId,
    isFamilyAdmin: person.personType?.isFamilyAdmin ?? false,
    deleted: person.deletedAt !== null,
  };
}

export async function loadKhenEtfiPersonContacts(
  personId: string,
  familyId: string | null,
): Promise<KhenEtfiPersonContacts> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiPersonContacts(
          $personId: uuid!
          $familyId: uuid
          $hasFamily: Boolean!
        ) {
          contacts(where: { personId: { _eq: $personId } }) {
            id
            phone
            isMainPhone
            createdAt
          }
          resolvedContacts(
            where: {
              effectiveFamilyId: { _eq: $familyId }
              personType: { isFamilyAdmin: { _eq: true } }
              _or: [
                { personId: { _isNull: true } }
                { personId: { _neq: $personId } }
              ]
            }
          ) @include(if: $hasFamily) {
            id
            phone
            isMainPhone
            createdAt
            personType {
              name
            }
          }
        }
      `,
      variables: { personId, familyId, hasFamily: familyId !== null },
      operationName: "khenEtfiPersonContacts",
    }),
  );
  const familyAdminRows: FamilyAdminContactRow[] = data["resolvedContacts"] ?? [];

  return {
    ownContacts: (data["contacts"] as ContactRow[]).map(contactOf),
    familyAdminContacts: familyAdminRows.map(
      (row): KhenEtfiFamilyAdminContact => ({
        ...contactOf(row),
        personTypeName: row.personType.name,
      }),
    ),
  };
}

function contactOf(row: ContactRow): KhenEtfiContact {
  return {
    id: row.id,
    phone: row.phone,
    isMainPhone: row.isMainPhone,
    createdAt: row.createdAt,
  };
}
