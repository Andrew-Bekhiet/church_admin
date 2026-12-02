import { createHmac, randomUUID } from "node:crypto";
import type { Response } from "express";
import type { Request } from "firebase-functions/v2/https";
import { coreEvents } from "../../src/khen_etfi/core_events";
import { runSql, sqlText } from "./local_hasura";

export const CORE_EVENTS_SECRET = "the-configured-core-events-secret";

export interface CoreEventEnvelope {
  id: string;
  type: string;
  occurred_at: string;
  data: unknown;
}

export function coreEventOf(type: string, data: unknown = {}): CoreEventEnvelope {
  return {
    id: `evt_${randomUUID()}`,
    type,
    occurred_at: "2026-12-02T10:00:00.000Z",
    data,
  };
}

export function configureCoreEventsSecret(secret: string | undefined = CORE_EVENTS_SECRET): () => void {
  const previousValue = process.env.KHEN_ETFI_CORE_EVENTS_SECRET;

  if (secret === undefined) {
    delete process.env.KHEN_ETFI_CORE_EVENTS_SECRET;
  } else {
    process.env.KHEN_ETFI_CORE_EVENTS_SECRET = secret;
  }

  return () => {
    if (previousValue === undefined) {
      delete process.env.KHEN_ETFI_CORE_EVENTS_SECRET;
    } else {
      process.env.KHEN_ETFI_CORE_EVENTS_SECRET = previousValue;
    }
  };
}

export interface CoreEventRequest {
  rawBody: Buffer;
  headers: Record<string, string>;
}

export function signedRequestOf(
  envelope: CoreEventEnvelope,
  {
    secret = CORE_EVENTS_SECRET,
    sentAtSeconds = Math.floor(Date.now() / 1000),
  }: { secret?: string; sentAtSeconds?: number } = {},
): CoreEventRequest {
  const rawBody = Buffer.from(JSON.stringify(envelope));
  const timestamp = String(sentAtSeconds);
  const signature = createHmac("sha256", secret).update(`${timestamp}.`).update(rawBody).digest("hex");

  return {
    rawBody,
    headers: {
      "x-core-event-id": envelope.id,
      "x-core-timestamp": timestamp,
      "x-core-signature": `sha256=${signature}`,
    },
  };
}

export async function postToCoreEvents(request: CoreEventRequest): Promise<number> {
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
    const header = (name: string) => request.headers[name.toLowerCase()];

    void coreEvents(
      {
        method: "POST",
        rawBody: request.rawBody,
        body: JSON.parse(request.rawBody.toString("utf8")),
        header,
        get: header,
      } as unknown as Request,
      response as unknown as Response,
    );
  });
}

export function postSignedCoreEvent(envelope: CoreEventEnvelope): Promise<number> {
  return postToCoreEvents(signedRequestOf(envelope));
}

export interface StoredCoreEvent {
  type: string;
  data: unknown;
  applied: boolean;
}

export async function storedCoreEventOf(id: string): Promise<StoredCoreEvent | undefined> {
  const rows = await runSql(
    `select type, data::text, applied_at is not null
     from integration.khen_etfi_core_events where id = ${sqlText(id)};`,
  );

  return rows.map(([type, data, applied]) => ({
    type,
    data: JSON.parse(data),
    applied: applied === "t",
  }))[0];
}

export interface RecordedSacramentDay {
  day: string;
  recordedBy: string;
}

export async function sacramentDaysOf(
  qualifiedTable: "history.confession_history" | "history.kodas_history",
  personId: string,
): Promise<RecordedSacramentDay[]> {
  const rows = await runSql(
    `select day_id::text, recorded_by from ${qualifiedTable}
     where person_id = '${personId}' order by day_id;`,
  );

  return rows.map(([day, recordedBy]) => ({ day, recordedBy }));
}

export interface StoredContact {
  phone: string;
  isMainPhone: boolean;
}

function storedContactsOf(rows: string[][]): StoredContact[] {
  return rows.map(([phone, isMainPhone]) => ({ phone, isMainPhone: isMainPhone === "t" }));
}

export async function ownContactsOf(personId: string): Promise<StoredContact[]> {
  return storedContactsOf(await runSql(
    `select phone, is_main_phone from public.contacts
     where person_id = '${personId}' order by is_main_phone desc, phone;`,
  ));
}

export async function unclaimedFamilyContactsOf(
  familyId: string,
  personTypeName: string,
): Promise<StoredContact[]> {
  return storedContactsOf(await runSql(
    `select c.phone, c.is_main_phone from public.contacts as c
     inner join public.person_types as t on t.id = c.person_type_id
     where c.family_id = '${familyId}' and t.name = ${sqlText(personTypeName)}
     order by c.is_main_phone desc, c.phone;`,
  ));
}

export async function editorsOfPerson(personId: string): Promise<string[]> {
  const rows = await runSql(
    `select recorded_by from history.edit_history
     where "table" = 'persons' and record_id = '${personId}' and recorded_by is not null
     order by "time";`,
  );

  return rows.map(([recordedBy]) => recordedBy);
}
