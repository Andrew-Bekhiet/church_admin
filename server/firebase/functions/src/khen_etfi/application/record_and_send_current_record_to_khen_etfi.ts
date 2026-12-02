import { DateTime } from "luxon";
import {
  KhenEtfiCoreClient,
  KhenEtfiCoreCollection,
} from "../core/khen_etfi_core_client";
import { recordCurrentPayloadAndGetUpdatedAt } from "../data/khen_etfi_sync_state";
import { KhenEtfiSyncKind } from "../domain/khen_etfi_record";

export async function recordAndSendCurrentRecordToKhenEtfi<Payload extends object>({
  kind,
  collection,
  ref,
  eventTime,
  core,
  currentPayload,
}: {
  kind: KhenEtfiSyncKind;
  collection: KhenEtfiCoreCollection;
  ref: string;
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
  currentPayload: () => Promise<Payload | null>;
}): Promise<void> {
  const recorded = await recordCurrentPayloadAndGetUpdatedAt({
    kind,
    ref,
    eventTime,
    currentPayload,
  });

  if (recorded === null) return;

  await core.putRecord(collection, ref, {
    ...recorded.payload,
    updated_at: recorded.updatedAt.toUTC().toISO(),
  });
}
