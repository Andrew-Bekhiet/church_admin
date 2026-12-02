import type { Response } from "express";
import type { Request } from "firebase-functions/v2/https";
import { syncToKhenEtfi } from "../../src/khen_etfi/sync_to_khen_etfi";
import { FakeKhenEtfiCore, startFakeKhenEtfiCore } from "./fake_khen_etfi_core";
import { runSql, sqlText } from "./local_hasura";

export const KHEN_ETFI_SYNC_SECRET = "the-configured-khen-etfi-sync-secret";

const KHEN_ETFI_ENVIRONMENT_NAMES = [
  "KHEN_ETFI_SYNC_WEBHOOK_SECRET",
  "KHEN_ETFI_CORE_URL",
  "KHEN_ETFI_INTEGRATION_KEY",
] as const;

export interface KhenEtfiTestEnvironment {
  core: FakeKhenEtfiCore;
  restore(): Promise<void>;
}

export async function startKhenEtfiTestEnvironment(): Promise<KhenEtfiTestEnvironment> {
  const core = await startFakeKhenEtfiCore();
  const previousValues = KHEN_ETFI_ENVIRONMENT_NAMES.map((name) => process.env[name]);

  process.env.KHEN_ETFI_SYNC_WEBHOOK_SECRET = KHEN_ETFI_SYNC_SECRET;
  process.env.KHEN_ETFI_CORE_URL = core.baseUrl;
  process.env.KHEN_ETFI_INTEGRATION_KEY = "the-integration-key";

  return {
    core,
    async restore() {
      KHEN_ETFI_ENVIRONMENT_NAMES.forEach((name, index) => {
        const previousValue = previousValues[index];

        if (previousValue === undefined) {
          delete process.env[name];
        } else {
          process.env[name] = previousValue;
        }
      });
      await core.close();
    },
  };
}

export interface HasuraEventFixture {
  qualifiedTable: string;
  op: "INSERT" | "UPDATE" | "DELETE" | "MANUAL";
  oldRow?: Record<string, unknown> | null;
  newRow?: Record<string, unknown> | null;
  createdAt: string;
}

export function hasuraEventOf(fixture: HasuraEventFixture): unknown {
  const [schema, name] = fixture.qualifiedTable.split(".");

  return {
    created_at: fixture.createdAt,
    delivery_info: { current_retry: 0, max_retries: 10 },
    event: {
      data: { old: fixture.oldRow ?? null, new: fixture.newRow ?? null },
      op: fixture.op,
      session_variables: null,
      trace_context: null,
    },
    id: "a831efa6-daee-43f6-935d-19e4d439b9d8",
    table: { name, schema },
    trigger: { name: `sync_${name}_to_khen_etfi` },
  };
}

export interface RecordedHasuraEventQuery {
  qualifiedTable: string;
  op: "INSERT" | "UPDATE" | "DELETE";
  rowId: string;
  rowIdColumn?: string;
}

export async function hasuraEventsRecordedFor(
  { qualifiedTable, op, rowId, rowIdColumn = "id" }: RecordedHasuraEventQuery,
): Promise<{ id: string; triggerName: string; event: HasuraRecordedEvent }[]> {
  const [schema, name] = qualifiedTable.split(".");
  const rowSide = op === "DELETE" ? "old" : "new";
  const rows = await runSql(
    `select id::text, trigger_name, payload::text from hdb_catalog.event_log
     where schema_name = ${sqlText(schema)} and table_name = ${sqlText(name)}
       and payload->>'op' = ${sqlText(op)}
       and payload->'data'->${sqlText(rowSide)}->>${sqlText(rowIdColumn)} = ${sqlText(rowId)}
     order by created_at desc;`,
  );

  return rows.map(([id, triggerName, payload]) => ({
    id,
    triggerName,
    event: JSON.parse(payload),
  }));
}

export interface HasuraRecordedEvent {
  op: string;
  data: { old: Record<string, unknown> | null; new: Record<string, unknown> | null };
}

export async function latestHasuraEventRecordedFor(
  query: RecordedHasuraEventQuery & { createdAt: string },
): Promise<unknown> {
  const [latest] = await hasuraEventsRecordedFor(query);

  if (!latest) {
    throw new Error(
      `Hasura recorded no ${query.op} event for ${query.qualifiedTable} ${query.rowId}`,
    );
  }

  const [schema, name] = query.qualifiedTable.split(".");

  return {
    created_at: query.createdAt,
    delivery_info: { current_retry: 0, max_retries: 10 },
    event: latest.event,
    id: latest.id,
    table: { name, schema },
    trigger: { name: latest.triggerName },
  };
}

export type HasuraEventWebhook = (req: Request, res: Response) => unknown;

export async function postHasuraEventTo(
  webhook: HasuraEventWebhook,
  body: unknown,
  secretHeader: string | undefined = KHEN_ETFI_SYNC_SECRET,
): Promise<number> {
  return new Promise((resolve) => {
    let status = 200;
    const response = {
      status(code: number) {
        status = code;

        return response;
      },
      send() {
        resolve(status);

        return response;
      },
    };

    void webhook(
      {
        method: "POST",
        body,
        header: (name: string) =>
          name === "X-Khen-Etfi-Sync-Secret" ? secretHeader : undefined,
      } as unknown as Request,
      response as unknown as Response,
    );
  });
}

export function postToSyncToKhenEtfi(
  body: unknown,
  secretHeader: string | undefined = KHEN_ETFI_SYNC_SECRET,
): Promise<number> {
  return postHasuraEventTo(syncToKhenEtfi, body, secretHeader);
}
