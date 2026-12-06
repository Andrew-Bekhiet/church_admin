import { DateTime } from "luxon";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { KHEN_ETFI_SYNC_KINDS } from "../domain/khen_etfi_record";
import { KhenEtfiCountsSideBySide, countsSideBySide } from "./khen_etfi_counts_side_by_side";
import {
  DEFAULT_KHEN_ETFI_CONCURRENCY,
  KhenEtfiOutcomeTally,
  emptyKhenEtfiOutcomeTally,
  planKhenEtfiRefreshOf,
  refreshKhenEtfiRecordsOf,
} from "./refresh_khen_etfi_records";
import {
  sacramentDatesNotRecordedByKhenEtfi,
  sendEverySacramentDateNotRecordedByKhenEtfi,
} from "./send_sacrament_dates_not_recorded_by_khen_etfi";

export interface KhenEtfiFirstSyncReport {
  outcomes: KhenEtfiOutcomeTally;
  counts: KhenEtfiCountsSideBySide;
}

export interface KhenEtfiFirstSyncPlan {
  steps: { name: string; records: number }[];
  counts: KhenEtfiCountsSideBySide;
}

const SACRAMENT_DATES_STEP = "sacrament dates";

export async function runKhenEtfiFirstSync({
  eventTime,
  core,
  concurrency = DEFAULT_KHEN_ETFI_CONCURRENCY,
}: {
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
  concurrency?: number;
}): Promise<KhenEtfiFirstSyncReport> {
  const outcomes = emptyKhenEtfiOutcomeTally();

  for (const kind of KHEN_ETFI_SYNC_KINDS) {
    await refreshKhenEtfiRecordsOf(kind, {
      request: { eventTime, core, skipUnchanged: false },
      tally: outcomes,
      concurrency,
    });
  }

  await sendEverySacramentDateNotRecordedByKhenEtfi({ core, counts: outcomes.sacraments, concurrency });

  return { outcomes, counts: await countsSideBySide(core) };
}

export async function planKhenEtfiFirstSync(
  { core }: { core: KhenEtfiCoreClient },
): Promise<KhenEtfiFirstSyncPlan> {
  const steps: KhenEtfiFirstSyncPlan["steps"] = [];

  for (const kind of KHEN_ETFI_SYNC_KINDS) {
    for (const { step, records } of await planKhenEtfiRefreshOf(kind)) {
      steps.push({ name: step.name, records: records.length });
    }
  }

  steps.push({
    name: SACRAMENT_DATES_STEP,
    records: (await sacramentDatesNotRecordedByKhenEtfi({ onOrAfterDay: null })).size,
  });

  return { steps, counts: await countsSideBySide(core) };
}
