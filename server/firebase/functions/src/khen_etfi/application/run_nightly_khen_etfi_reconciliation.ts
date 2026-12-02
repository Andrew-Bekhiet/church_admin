import { DateTime } from "luxon";
import { errorMessageOf } from "../../error_message_of";
import { CAIRO_TIME_ZONE } from "../../fingerprint/domain/cairo_wall_clock";
import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { deleteCoreEventsReceivedBefore } from "../data/khen_etfi_core_events_inbox";
import { KHEN_ETFI_SYNC_KINDS, KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import { KhenEtfiKindReconciliation, reconcileKhenEtfiKind } from "./reconcile_khen_etfi_kind";
import {
  DEFAULT_KHEN_ETFI_CONCURRENCY,
  KhenEtfiOutcomeCounts,
  emptyKhenEtfiOutcomeTally,
  refreshKhenEtfiRecordsOf,
} from "./refresh_khen_etfi_records";
import { sendSacramentDatesNotRecordedByKhenEtfiOnOrAfter } from "./send_sacrament_dates_not_recorded_by_khen_etfi";

const MS_PER_SECOND = 1000;
const DAYS_CORE_EVENTS_ARE_KEPT = 30;
const DAYS_OF_SACRAMENT_DATES_RESENT = 30;
const OLD_CORE_EVENTS_STEP = "Khen Etfi messages received over 30 days before";
const RECENT_SACRAMENT_DATES_STEP = "sacrament dates of the last 30 days";

type KhenEtfiNightlyStep =
  | KhenEtfiSyncKind
  | typeof OLD_CORE_EVENTS_STEP
  | typeof RECENT_SACRAMENT_DATES_STEP;

export type KhenEtfiRefreshedKindReconciliation = KhenEtfiKindReconciliation & {
  refreshed: KhenEtfiOutcomeCounts;
};

export interface KhenEtfiNightlyReport {
  deletedCoreEventCount: number;
  kinds: Record<KhenEtfiSyncKind, KhenEtfiRefreshedKindReconciliation>;
  sacramentDates: KhenEtfiOutcomeCounts;
}

interface NightlyRequest {
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
  concurrency: number;
}

export async function runNightlyKhenEtfiReconciliation({
  eventTime,
  core,
  concurrency = DEFAULT_KHEN_ETFI_CONCURRENCY,
}: {
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
  concurrency?: number;
}): Promise<KhenEtfiNightlyReport> {
  const failedSteps: KhenEtfiNightlyStep[] = [];
  const resultOrLoggedFailure = async <Result>(
    step: KhenEtfiNightlyStep,
    work: () => Promise<Result>,
  ): Promise<Result | null> => {
    const startedAt = Date.now();

    try {
      return await work();
    } catch (e) {
      failedSteps.push(step);
      console.error("Failed a step of the nightly Khen Etfi reconciliation", {
        step,
        seconds: (Date.now() - startedAt) / MS_PER_SECOND,
        message: errorMessageOf(e),
      });

      return null;
    }
  };

  const deletedCoreEventCount = await resultOrLoggedFailure(
    OLD_CORE_EVENTS_STEP,
    () => deleteCoreEventsReceivedMoreThan30DaysBefore(eventTime),
  );
  const kinds: Partial<KhenEtfiNightlyReport["kinds"]> = {};

  for (const kind of KHEN_ETFI_SYNC_KINDS) {
    const reconciliation = await resultOrLoggedFailure(
      kind,
      () => refreshAndReconcileKind(kind, { eventTime, core, concurrency }),
    );

    if (reconciliation !== null) kinds[kind] = reconciliation;
  }

  const sacramentDates = await resultOrLoggedFailure(
    RECENT_SACRAMENT_DATES_STEP,
    () => resendSacramentDatesOfTheLast30DaysInCairo({ eventTime, core, concurrency }),
  );

  if (failedSteps.length > 0) {
    throw new Error(`The Khen Etfi reconciliation failed for ${failedSteps.join(", ")}`);
  }

  return {
    deletedCoreEventCount: deletedCoreEventCount as number,
    kinds: kinds as KhenEtfiNightlyReport["kinds"],
    sacramentDates: sacramentDates as KhenEtfiOutcomeCounts,
  };
}

async function resendSacramentDatesOfTheLast30DaysInCairo(
  { eventTime, core, concurrency }: NightlyRequest,
): Promise<KhenEtfiOutcomeCounts> {
  const counts = emptyKhenEtfiOutcomeTally().sacraments;
  const firstDay = eventTime.setZone(CAIRO_TIME_ZONE)
    .minus({ days: DAYS_OF_SACRAMENT_DATES_RESENT })
    .toISODate() as string;

  await sendSacramentDatesNotRecordedByKhenEtfiOnOrAfter(firstDay, { core, counts, concurrency });
  console.log("Resent the sacrament dates of the last 30 days to the Khen Etfi Core", { firstDay, counts });

  return counts;
}

async function deleteCoreEventsReceivedMoreThan30DaysBefore(eventTime: DateTime): Promise<number> {
  const deletedCount = await deleteCoreEventsReceivedBefore(
    eventTime.minus({ days: DAYS_CORE_EVENTS_ARE_KEPT }),
  );

  console.log("Deleted the Khen Etfi messages received over 30 days before the night", { deletedCount });

  return deletedCount;
}

async function refreshAndReconcileKind(
  kind: KhenEtfiSyncKind,
  { eventTime, core, concurrency }: NightlyRequest,
): Promise<KhenEtfiRefreshedKindReconciliation> {
  const startedAt = Date.now();
  const tally = emptyKhenEtfiOutcomeTally();

  await refreshKhenEtfiRecordsOf(kind, {
    request: { eventTime, core, skipUnchanged: true },
    tally,
    concurrency,
  });
  const reconciliation = await reconcileKhenEtfiKind(kind, { core, concurrency });

  console.log("Reconciled a kind with the Khen Etfi Core", {
    kind,
    seconds: (Date.now() - startedAt) / MS_PER_SECOND,
    refreshed: tally[kind],
    missing: reconciliation.firstCheck.missing.length,
    stale: reconciliation.firstCheck.stale.length,
    extra: reconciliation.firstCheck.extra.length,
    resent: reconciliation.resent,
  });

  return { refreshed: tally[kind], ...reconciliation };
}
