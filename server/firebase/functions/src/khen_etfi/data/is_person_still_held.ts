import { z } from "zod";
import { hasuraDataOrThrow } from "../../platform/hasura/hasura_data_or_throw";

export async function isPersonStillHeld(personRef: string): Promise<boolean> {
  if (!z.uuid().safeParse(personRef).success) return false;

  const data = await hasuraDataOrThrow({
    query: `
      query khenEtfiPersonStillHeld($personId: uuid!) {
        personsByPk(id: $personId) {
          deletedAt
        }
      }
    `,
    variables: { personId: personRef },
    operationName: "khenEtfiPersonStillHeld",
  });
  const person = data["personsByPk"];

  return person != null && person.deletedAt === null;
}
