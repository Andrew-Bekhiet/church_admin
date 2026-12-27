import { DateTime } from "luxon";
import { errorMessageOf } from "../../platform/pure/error_message_of";
import { CAIRO_TIME_ZONE } from "../../platform/pure/cairo_time";
import { KhenEtfiCoreClient } from "../data/khen_etfi_core_client";
import { deleteCoreEventsReceivedBefore } from "../data/khen_etfi_core_events_inbox";
import { KHEN_ETFI_SYNC_KINDS, KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import {
  KhenEtfiKindReconciliation,
  countOfDifferencesResendingShouldHaveFixedIn,
  reconcileKhenEtfiKind,
} from "./reconcile_khen_etfi_kind";
import {
  DEFAULT_KHEN_ETFI_CONCURRENCY,
  KhenEtfiOutcomeCounts,
  emptyKhenEtfiOutcomeTally,
  refreshKhenEtfiRecordsOf,
} from "./refresh_khen_etfi_records";
import { sendSacramentDatesNotRecordedByKhenEtfiOnOrAfter } from "./send_sacrament_dates_not_recorded_by_khen_etfi";

const MS_PER_SECOND = 1000;
const SHARE_OF_THE_TIMEOUT_WORTH_A_WARNING = 0.7;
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

export interface KhenEtfiNightlyHousekeepingReport {
  deletedCoreEventCount: number;
  sacramentDates: KhenEtfiOutcomeCounts;
}

export interface KhenEtfiNightlyReport extends KhenEtfiNightlyHousekeepingReport {
  kinds: Record<KhenEtfiSyncKind, KhenEtfiRefreshedKindReconciliation>;
}

interface NightlyRequest {
  eventTime: DateTime;
  core: KhenEtfiCoreClient;
  concurrency?: number;
}

interface NightlyBudget {
  timeoutSeconds: number;
  now?: () => number;
}

export async function runNightlyKhenEtfiReconciliationOf(
  kind: KhenEtfiSyncKind,
  { timeoutSeconds, now = Date.now, ...request }: NightlyRequest & NightlyBudget,
): Promise<KhenEtfiRefreshedKindReconciliation> {
  return warningPastMostOfTheTimeout(kind, { timeoutSeconds, now }, async () => {
    const reconciliation = await refreshAndReconcileKind(kind, request);

    if (countOfDifferencesResendingShouldHaveFixedIn(reconciliation) > 0) {
      throw new Error(`Differences with the Khen Etfi Core remain after resending ${kind}`);
    }

    if (reconciliation.refreshed.failed > 0) {
      throw new Error(
        `Failed to refresh ${kind} records for the Khen Etfi Core: ${reconciliation.refreshed.failed} failed`,
      );
    }

    return reconciliation;
  });
}

export async function runNightlyKhenEtfiHousekeeping(
  { timeoutSeconds, now = Date.now, ...request }: NightlyRequest & NightlyBudget,
): Promise<KhenEtfiNightlyHousekeepingReport> {
  return warningPastMostOfTheTimeout("housekeeping", { timeoutSeconds, now }, async () => {
    const steps = nightlyStepsGoingOnPastFailures();
    const report = await housekeepingOf(request, steps);

    steps.throwIfAnyFailed();

    const housekeeping = report as KhenEtfiNightlyHousekeepingReport;

    if (housekeeping.sacramentDates.failed > 0) {
      throw new Error(
        `Failed to resend persons' sacrament dates to the Khen Etfi Core: ${housekeeping.sacramentDates.failed} failed`,
      );
    }

    return housekeeping;
  });
}

export async function runNightlyKhenEtfiReconciliation(
  request: NightlyRequest,
): Promise<KhenEtfiNightlyReport> {
  const steps = nightlyStepsGoingOnPastFailures();
  const kinds: Partial<KhenEtfiNightlyReport["kinds"]> = {};

  for (const kind of KHEN_ETFI_SYNC_KINDS) {
    const reconciliation = await steps.resultOrLoggedFailure(kind, () => refreshAndReconcileKind(kind, request));

    if (reconciliation !== null) kinds[kind] = reconciliation;
  }

  const housekeeping = await housekeepingOf(request, steps);

  steps.throwIfAnyFailed();

  return { ...housekeeping, kinds: kinds as KhenEtfiNightlyReport["kinds"] } as KhenEtfiNightlyReport;
}

async function housekeepingOf(
  request: NightlyRequest,
  steps: NightlyStepsGoingOnPastFailures,
): Promise<{ deletedCoreEventCount: number | null; sacramentDates: KhenEtfiOutcomeCounts | null }> {
  return {
    deletedCoreEventCount: await steps.resultOrLoggedFailure(
      OLD_CORE_EVENTS_STEP,
      () => deleteCoreEventsReceivedMoreThan30DaysBefore(request.eventTime),
    ),
    sacramentDates: await steps.resultOrLoggedFailure(
      RECENT_SACRAMENT_DATES_STEP,
      () => resendSacramentDatesOfTheLast30DaysInCairo(request),
    ),
  };
}

interface NightlyStepsGoingOnPastFailures {
  resultOrLoggedFailure<Result>(step: KhenEtfiNightlyStep, work: () => Promise<Result>): Promise<Result | null>;
  throwIfAnyFailed(): void;
}

function nightlyStepsGoingOnPastFailures(): NightlyStepsGoingOnPastFailures {
  const failedSteps: KhenEtfiNightlyStep[] = [];

  return {
    async resultOrLoggedFailure(step, work) {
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
    },
    throwIfAnyFailed() {
      if (failedSteps.length > 0) {
        throw new Error(`The Khen Etfi reconciliation failed for ${failedSteps.join(", ")}`);
      }
    },
  };
}

async function warningPastMostOfTheTimeout<Result>(
  step: KhenEtfiSyncKind | "housekeeping",
  { timeoutSeconds, now }: Required<NightlyBudget>,
  work: () => Promise<Result>,
): Promise<Result> {
  const startedAt = now();

  try {
    return await work();
  } finally {
    const seconds = (now() - startedAt) / MS_PER_SECOND;

    if (seconds > timeoutSeconds * SHARE_OF_THE_TIMEOUT_WORTH_A_WARNING) {
      console.warn("A nightly Khen Etfi run took over 70% of its timeout", { step, seconds, timeoutSeconds });
    }
  }
}

async function resendSacramentDatesOfTheLast30DaysInCairo(
  { eventTime, core, concurrency = DEFAULT_KHEN_ETFI_CONCURRENCY }: NightlyRequest,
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
  { eventTime, core, concurrency = DEFAULT_KHEN_ETFI_CONCURRENCY }: NightlyRequest,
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
