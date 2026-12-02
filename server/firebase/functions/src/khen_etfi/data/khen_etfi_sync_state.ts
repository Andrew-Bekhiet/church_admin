import { DateTime } from "luxon";
import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import { updatedAtToRecord } from "../domain/khen_etfi_updated_at";

const MAX_PASSES_UNTIL_SYNC_STATE_MATCHES_SOURCE = 6;

export interface RecordedKhenEtfiPayload<Payload> {
  payload: Payload;
  updatedAt: DateTime;
  changed: boolean;
}

export interface StoredKhenEtfiRecord {
  payload: unknown;
  updatedAt: DateTime;
}

interface StoredRow {
  payload: unknown;
  hasuraUpdatedAt: string;
}

export async function recordCurrentPayloadAndGetUpdatedAt<Payload>({
  kind,
  ref,
  eventTime,
  currentPayload,
}: {
  kind: KhenEtfiSyncKind;
  ref: string;
  eventTime: DateTime;
  currentPayload: (sentBefore: unknown | null) => Promise<Payload | null>;
}): Promise<RecordedKhenEtfiPayload<Payload> | null> {
  let thisCallRecordedAChange = false;

  for (
    let pass = 1;
    pass <= MAX_PASSES_UNTIL_SYNC_STATE_MATCHES_SOURCE;
    pass++
  ) {
    const stored = await storedRowOf(kind, ref);
    const payload = await currentPayload(stored?.payload ?? null);

    if (payload === null) return null;

    const { changed, updatedAt } = updatedAtToRecord(
      stored && {
        payload: stored.payload,
        updatedAt: DateTime.fromISO(stored.hasuraUpdatedAt),
      },
      payload,
      eventTime,
    );

    if (!changed) return { payload, updatedAt, changed: thisCallRecordedAChange };

    const wroteBeforeAnyOtherEvent = stored === null
      ? await insertIfStillAbsent(kind, ref, payload, updatedAt)
      : await replaceIfStillStoredAt(
        kind,
        ref,
        stored.hasuraUpdatedAt,
        payload,
        updatedAt,
      );

    thisCallRecordedAChange ||= wroteBeforeAnyOtherEvent;
  }

  throw new Error(
    `The Khen Etfi sync state of ${kind} ${ref} and its source kept changing`,
  );
}

export async function storedKhenEtfiRecordOf(
  kind: KhenEtfiSyncKind,
  ref: string,
): Promise<StoredKhenEtfiRecord | null> {
  const stored = await storedRowOf(kind, ref);

  return stored && {
    payload: stored.payload,
    updatedAt: DateTime.fromISO(stored.hasuraUpdatedAt),
  };
}

async function storedRowOf(
  kind: KhenEtfiSyncKind,
  ref: string,
): Promise<StoredRow | null> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        query khenEtfiSyncState($kind: String!, $ref: String!) {
          integrationKhenEtfiSyncStateByPk(kind: $kind, ref: $ref) {
            payload
            updatedAt
          }
        }
      `,
      variables: { kind, ref },
      operationName: "khenEtfiSyncState",
    }),
  );
  const row = data["integrationKhenEtfiSyncStateByPk"];

  return row ? { payload: row.payload, hasuraUpdatedAt: row.updatedAt } : null;
}

async function insertIfStillAbsent(
  kind: KhenEtfiSyncKind,
  ref: string,
  payload: unknown,
  updatedAt: DateTime,
): Promise<boolean> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        mutation insertKhenEtfiSyncStateIfAbsent(
          $row: IntegrationKhenEtfiSyncStateInsertInput!
        ) {
          insertIntegrationKhenEtfiSyncState(
            objects: [$row]
            onConflict: { constraint: khen_etfi_sync_state_pkey, updateColumns: [] }
          ) {
            affectedRows
          }
        }
      `,
      variables: {
        row: { kind, ref, payload, updatedAt: updatedAt.toUTC().toISO() },
      },
      operationName: "insertKhenEtfiSyncStateIfAbsent",
    }),
  );

  return data["insertIntegrationKhenEtfiSyncState"].affectedRows === 1;
}

async function replaceIfStillStoredAt(
  kind: KhenEtfiSyncKind,
  ref: string,
  storedHasuraUpdatedAt: string,
  payload: unknown,
  updatedAt: DateTime,
): Promise<boolean> {
  const data = dataOrThrow(
    await makeGraphqlRequest({
      query: `
        mutation replaceKhenEtfiSyncStateIfStoredAt(
          $kind: String!
          $ref: String!
          $storedUpdatedAt: timestamptz!
          $payload: jsonb!
          $updatedAt: timestamptz!
        ) {
          updateIntegrationKhenEtfiSyncState(
            where: {
              kind: { _eq: $kind }
              ref: { _eq: $ref }
              updatedAt: { _eq: $storedUpdatedAt }
            }
            _set: { payload: $payload, updatedAt: $updatedAt }
          ) {
            affectedRows
          }
        }
      `,
      variables: {
        kind,
        ref,
        storedUpdatedAt: storedHasuraUpdatedAt,
        payload,
        updatedAt: updatedAt.toUTC().toISO(),
      },
      operationName: "replaceKhenEtfiSyncStateIfStoredAt",
    }),
  );

  return data["updateIntegrationKhenEtfiSyncState"].affectedRows === 1;
}
