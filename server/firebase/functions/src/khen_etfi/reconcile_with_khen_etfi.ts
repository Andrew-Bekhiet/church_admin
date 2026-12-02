import { onSchedule } from "firebase-functions/v2/scheduler";
import { DateTime } from "luxon";
import { hasuraAdminSecret } from "../secrets";
import { runNightlyKhenEtfiReconciliation } from "./application/run_nightly_khen_etfi_reconciliation";
import { KhenEtfiCallPacer } from "./core/khen_etfi_call_pacer";
import { KhenEtfiCoreClient } from "./core/khen_etfi_core_client";
import { khenEtfiCoreUrl, khenEtfiIntegrationKey } from "./secrets";

const LONGEST_TIMEOUT_OF_A_SCHEDULED_FUNCTION_SECONDS = 1800;

export const reconcileWithKhenEtfi = onSchedule(
  {
    schedule: "0 3 * * *",
    timeZone: "Africa/Cairo",
    timeoutSeconds: LONGEST_TIMEOUT_OF_A_SCHEDULED_FUNCTION_SECONDS,
    retryCount: 0,
    secrets: [hasuraAdminSecret, khenEtfiCoreUrl, khenEtfiIntegrationKey],
  },
  async () => {
    await runNightlyKhenEtfiReconciliation({
      eventTime: DateTime.now(),
      core: KhenEtfiCoreClient.fromSecrets({ pacer: new KhenEtfiCallPacer() }),
    });
  },
);
