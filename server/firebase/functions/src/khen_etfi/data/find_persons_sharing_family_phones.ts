import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";

export interface ContactOwner {
  familyId: string | null;
  isFamilyAdmin: boolean;
}

export async function familyMemberIdsOf(familyIds: string[]): Promise<string[]> {
  if (familyIds.length === 0) return [];

  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiFamilyMemberIds($familyIds: [uuid!]!) {
          persons(where: { familyId: { _in: $familyIds } }, orderBy: { id: ASC }) {
            id
          }
        }
      `,
      variables: { familyIds },
      operationName: "khenEtfiFamilyMemberIds",
    }),
  );

  return (data["persons"] as { id: string }[]).map((person) => person.id);
}

export async function isAnyFamilyAdminPersonType(
  personTypeIds: string[],
): Promise<boolean> {
  if (personTypeIds.length === 0) return false;

  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiFamilyAdminPersonTypes($personTypeIds: [uuid!]!) {
          personTypes(
            where: { id: { _in: $personTypeIds }, isFamilyAdmin: { _eq: true } }
            limit: 1
          ) {
            id
          }
        }
      `,
      variables: { personTypeIds },
      operationName: "khenEtfiFamilyAdminPersonTypes",
    }),
  );

  return (data["personTypes"] as unknown[]).length > 0;
}

export async function contactOwnerOf(
  personId: string,
): Promise<ContactOwner | null> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiContactOwner($personId: uuid!) {
          personsByPk(id: $personId) {
            familyId
            personType {
              isFamilyAdmin
            }
          }
        }
      `,
      variables: { personId },
      operationName: "khenEtfiContactOwner",
    }),
  );
  const owner = data["personsByPk"];

  if (!owner) return null;

  return {
    familyId: owner.familyId,
    isFamilyAdmin: owner.personType?.isFamilyAdmin ?? false,
  };
}
