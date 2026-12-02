import { runSql, sqlText } from "./local_hasura";

export async function seedKhenEtfiSyncState(
  kind: string,
  ref: string,
  payload: unknown,
  updatedAt: string,
): Promise<void> {
  await runSql(
    `insert into integration.khen_etfi_sync_state (kind, ref, payload, updated_at)
     values (${sqlText(kind)}, ${sqlText(ref)}, ${sqlText(JSON.stringify(payload))}::jsonb, '${updatedAt}');`,
  );
}

export interface StoredKhenEtfiSyncState {
  payload: unknown;
  updatedAt: string;
}

export async function khenEtfiSyncStateOf(
  kind: string,
  ref: string,
): Promise<StoredKhenEtfiSyncState | undefined> {
  const rows = await runSql(
    `select payload::text, to_char(updated_at at time zone 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"')
     from integration.khen_etfi_sync_state
     where kind = ${sqlText(kind)} and ref = ${sqlText(ref)};`,
  );

  return rows.map(([payload, updatedAt]) => ({
    payload: JSON.parse(payload),
    updatedAt,
  }))[0];
}
