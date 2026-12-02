import { z } from "zod";
import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";

export async function isPersonStillHeld(personRef: string): Promise<boolean> {
  if (!z.uuid().safeParse(personRef).success) return false;

  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiPersonStillHeld($personId: uuid!) {
          personsByPk(id: $personId) {
            deletedAt
          }
        }
      `,
      variables: { personId: personRef },
      operationName: "khenEtfiPersonStillHeld",
    }),
  );
  const person = data["personsByPk"];

  return person != null && person.deletedAt === null;
}
