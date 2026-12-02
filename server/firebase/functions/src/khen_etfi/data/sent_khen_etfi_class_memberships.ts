import { DateTime } from "luxon";
import { z } from "zod";
import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { CLASS_MEMBERSHIP_REF_PREFIX } from "../domain/khen_etfi_membership";

export interface SentClassMembershipRow {
  personId: string;
  classId: string;
  deleted: boolean;
  updatedAt: DateTime;
}

const CLASS_COHORT_REF_PREFIX = "cls:";

const sentMembershipPayload = z.object({
  person_ref: z.string(),
  cohort_ref: z.string().startsWith(CLASS_COHORT_REF_PREFIX),
  deleted: z.literal(true).optional(),
});

export async function classMembershipsSentFor(
  sentFor: { personRef: string } | { cohortRef: string },
): Promise<SentClassMembershipRow[]> {
  const [refColumn, refValue] = "personRef" in sentFor
    ? ["personRef", sentFor.personRef]
    : ["cohortRef", sentFor.cohortRef];
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiClassMembershipsSent($refValue: String!, $refPrefix: String!) {
          integrationKhenEtfiSyncStateWithRefs(
            where: {
              kind: { _eq: "assignment" }
              ${refColumn}: { _eq: $refValue }
              ref: { _like: $refPrefix }
            }
          ) {
            payload
            updatedAt
          }
        }
      `,
      variables: { refValue, refPrefix: `${CLASS_MEMBERSHIP_REF_PREFIX}%` },
      operationName: "khenEtfiClassMembershipsSent",
    }),
  );
  const rows: { payload: unknown; updatedAt: string }[] =
    data["integrationKhenEtfiSyncStateWithRefs"];

  return rows.map((row) => {
    const payload = sentMembershipPayload.parse(row.payload);

    return {
      personId: payload.person_ref,
      classId: payload.cohort_ref.slice(CLASS_COHORT_REF_PREFIX.length),
      deleted: payload.deleted === true,
      updatedAt: DateTime.fromISO(row.updatedAt),
    };
  });
}
