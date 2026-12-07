import { DateTime } from "luxon";
import {
  KHEN_ETFI_CORE_COLLECTION_OF_KIND,
  KhenEtfiCoreClient,
  KhenEtfiPutOutcome,
} from "../core/khen_etfi_core_client";
import { recordCurrentPayloadAndGetUpdatedAt } from "../data/khen_etfi_sync_state";
import { KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import { khenEtfiUpdatedAtText } from "../domain/khen_etfi_updated_at";

export type KhenEtfiSendOutcome = KhenEtfiPutOutcome | "not_sent";

export interface KhenEtfiSendRequest {
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
  skipUnchanged?: boolean;
}

export async function recordAndSendCurrentRecordToKhenEtfi<Payload extends object>({
  kind,
  ref,
  eventTime,
  core,
  skipUnchanged = false,
  currentPayload,
}: KhenEtfiSendRequest & {
  kind: KhenEtfiSyncKind;
  ref: string;
  currentPayload: (sentBefore: unknown | null) => Promise<Payload | null>;
}): Promise<KhenEtfiSendOutcome> {
  const recorded = await recordCurrentPayloadAndGetUpdatedAt({
    kind,
    ref,
    eventTime,
    currentPayload,
  });

  if (recorded === null) return "not_sent";
  if (skipUnchanged && !recorded.changed) return "not_sent";

  return core.putRecord(KHEN_ETFI_CORE_COLLECTION_OF_KIND[kind], ref, {
    ...recorded.payload,
    updated_at: khenEtfiUpdatedAtText(recorded.updatedAt),
  });
}
