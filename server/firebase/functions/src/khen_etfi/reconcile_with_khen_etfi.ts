import { onSchedule } from "firebase-functions/v2/scheduler";
import { DateTime } from "luxon";
import { hasuraAdminSecret, khenEtfiCoreUrl, khenEtfiIntegrationKey } from "../platform/secrets";
import {
  runNightlyKhenEtfiHousekeeping,
  runNightlyKhenEtfiReconciliationOf,
} from "./application/run_nightly_khen_etfi_reconciliation";
import { KhenEtfiCallPacer } from "./data/khen_etfi_call_pacer";
import { KhenEtfiCoreClient } from "./data/khen_etfi_core_client";
import { KhenEtfiSyncKind } from "./domain/khen_etfi_record";

const LONGEST_TIMEOUT_OF_A_SCHEDULED_FUNCTION_SECONDS = 1800;

function nightlyOptionsAt(schedule: string) {
  return {
    schedule,
    timeZone: "Africa/Cairo",
    timeoutSeconds: LONGEST_TIMEOUT_OF_A_SCHEDULED_FUNCTION_SECONDS,
    retryCount: 0,
    secrets: [hasuraAdminSecret, khenEtfiCoreUrl, khenEtfiIntegrationKey],
  };
}

function tonightsRequest() {
  return {
    eventTime: DateTime.now(),
    core: KhenEtfiCoreClient.fromSecrets({ pacer: new KhenEtfiCallPacer() }),
    timeoutSeconds: LONGEST_TIMEOUT_OF_A_SCHEDULED_FUNCTION_SECONDS,
  };
}

function nightlyReconciliationOf(kind: KhenEtfiSyncKind, schedule: string) {
  return onSchedule(nightlyOptionsAt(schedule), async () => {
    await runNightlyKhenEtfiReconciliationOf(kind, tonightsRequest());
  });
}

export const reconcileKhenEtfiCohorts = nightlyReconciliationOf("cohort", "0 2 * * *");

export const reconcileKhenEtfiPersons = nightlyReconciliationOf("person", "35 2 * * *");

export const reconcileKhenEtfiUsers = nightlyReconciliationOf("user", "10 3 * * *");

export const reconcileKhenEtfiAssignments = nightlyReconciliationOf("assignment", "45 3 * * *");

export const resendKhenEtfiSacramentDatesAndForgetOldMessages = onSchedule(
  nightlyOptionsAt("20 4 * * *"),
  async () => {
    await runNightlyKhenEtfiHousekeeping(tonightsRequest());
  },
);
