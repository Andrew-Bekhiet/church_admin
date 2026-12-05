import { DateTime } from "luxon";
import {
  KHEN_ETFI_CORE_COLLECTION_OF_KIND,
  KhenEtfiCoreClient,
} from "../core/khen_etfi_core_client";
import { recordCurrentPayloadAndGetUpdatedAt } from "../data/khen_etfi_sync_state";
import { KhenEtfiSyncKind } from "../domain/khen_etfi_record";

export async function recordAndSendCurrentRecordToKhenEtfi<Payload extends object>({
  kind,
  ref,
  eventTime,
  core,
  currentPayload,
}: {
  kind: KhenEtfiSyncKind;
  ref: string;
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
  currentPayload: (sentBefore: unknown | null) => Promise<Payload | null>;
}): Promise<void> {
  const recorded = await recordCurrentPayloadAndGetUpdatedAt({
    kind,
    ref,
    eventTime,
    currentPayload,
  });

  if (recorded === null) return;

  await core.putRecord(KHEN_ETFI_CORE_COLLECTION_OF_KIND[kind], ref, {
    ...recorded.payload,
    updated_at: recorded.updatedAt.toUTC().toISO(),
  });
}
