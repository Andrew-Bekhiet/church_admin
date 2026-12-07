import { DateTime } from "luxon";
import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { KHEN_ETFI_SYNC_KINDS, KhenEtfiSyncKind } from "../domain/khen_etfi_record";

export const KHEN_ETFI_SYNC_STATE_PAGE_SIZE = 1000;

export interface KhenEtfiSyncStateEntry {
  ref: string;
  updatedAt: DateTime;
  sentAsDeleted: boolean;
}

export async function khenEtfiSyncStatePageAfter(
  kind: KhenEtfiSyncKind,
  afterRef: string | null,
): Promise<KhenEtfiSyncStateEntry[]> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiSyncStatePage($kind: String!, $afterRef: String!, $limit: Int!) {
          integrationKhenEtfiSyncState(
            where: { kind: { _eq: $kind }, ref: { _gt: $afterRef } }
            orderBy: { ref: ASC }
            limit: $limit
          ) {
            ref
            updatedAt
            deleted: payload(path: "deleted")
          }
        }
      `,
      variables: { kind, afterRef: afterRef ?? "", limit: KHEN_ETFI_SYNC_STATE_PAGE_SIZE },
      operationName: "khenEtfiSyncStatePage",
    }),
  );
  const rows: { ref: string; updatedAt: string; deleted: unknown }[] = data["integrationKhenEtfiSyncState"];

  return rows.map((row) => ({
    ref: row.ref,
    updatedAt: DateTime.fromISO(row.updatedAt),
    sentAsDeleted: row.deleted === true,
  }));
}

export async function allKhenEtfiSyncStateEntriesOf(
  kind: KhenEtfiSyncKind,
): Promise<KhenEtfiSyncStateEntry[]> {
  const entries: KhenEtfiSyncStateEntry[] = [];

  for (
    let page = await khenEtfiSyncStatePageAfter(kind, null);
    page.length > 0;
    page = page.length < KHEN_ETFI_SYNC_STATE_PAGE_SIZE
      ? []
      : await khenEtfiSyncStatePageAfter(kind, page[page.length - 1].ref)
  ) {
    entries.push(...page);
  }

  return entries;
}

export async function khenEtfiSyncStateRowCountsByKind(): Promise<Record<KhenEtfiSyncKind, number>> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiSyncStateRowCounts {
          ${KHEN_ETFI_SYNC_KINDS.map((kind) => `
            ${kind}: integrationKhenEtfiSyncStateAggregate(where: { kind: { _eq: "${kind}" } }) {
              aggregate {
                count
              }
            }
          `).join("")}
        }
      `,
      variables: {},
      operationName: "khenEtfiSyncStateRowCounts",
    }),
  );

  return Object.fromEntries(
    KHEN_ETFI_SYNC_KINDS.map((kind) => [kind, data[kind].aggregate.count as number]),
  ) as Record<KhenEtfiSyncKind, number>;
}
