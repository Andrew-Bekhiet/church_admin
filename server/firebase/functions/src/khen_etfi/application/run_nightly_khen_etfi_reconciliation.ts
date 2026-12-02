import { DateTime } from "luxon";
import { errorMessageOf } from "../../error_message_of";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { KHEN_ETFI_SYNC_KINDS, KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import { KhenEtfiKindReconciliation, reconcileKhenEtfiKind } from "./reconcile_khen_etfi_kind";
import {
  DEFAULT_KHEN_ETFI_CONCURRENCY,
  KhenEtfiOutcomeCounts,
  emptyKhenEtfiOutcomeTally,
  refreshKhenEtfiRecordsOf,
} from "./refresh_khen_etfi_records";

const MS_PER_SECOND = 1000;

export type KhenEtfiNightlyReport = Record<
  KhenEtfiSyncKind,
  KhenEtfiKindReconciliation & { refreshed: KhenEtfiOutcomeCounts }
>;

export async function runNightlyKhenEtfiReconciliation({
  eventTime,
  core,
  concurrency = DEFAULT_KHEN_ETFI_CONCURRENCY,
}: {
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
  concurrency?: number;
}): Promise<KhenEtfiNightlyReport> {
  const report: Partial<KhenEtfiNightlyReport> = {};
  const failedKinds: KhenEtfiSyncKind[] = [];

  for (const kind of KHEN_ETFI_SYNC_KINDS) {
    const startedAt = Date.now();
    const tally = emptyKhenEtfiOutcomeTally();

    try {
      await refreshKhenEtfiRecordsOf(kind, {
        request: { eventTime, core, skipUnchanged: true },
        tally,
        concurrency,
      });
      const reconciliation = await reconcileKhenEtfiKind(kind, { core, concurrency });

      report[kind] = { refreshed: tally[kind], ...reconciliation };
      console.log("Reconciled a kind with the Khen Etfi Core", {
        kind,
        seconds: (Date.now() - startedAt) / MS_PER_SECOND,
        refreshed: tally[kind],
        missing: reconciliation.firstCheck.missing.length,
        stale: reconciliation.firstCheck.stale.length,
        extra: reconciliation.firstCheck.extra.length,
        resent: reconciliation.resent,
      });
    } catch (e) {
      failedKinds.push(kind);
      console.error("Failed to reconcile a kind with the Khen Etfi Core", {
        kind,
        seconds: (Date.now() - startedAt) / MS_PER_SECOND,
        message: errorMessageOf(e),
      });
    }
  }

  if (failedKinds.length > 0) {
    throw new Error(`The Khen Etfi reconciliation failed for ${failedKinds.join(", ")}`);
  }

  return report as KhenEtfiNightlyReport;
}
