import { DateTime } from "luxon";
import { errorMessageOf } from "../error_message_of";
import { reconcileRunDifferencesOf } from "./application/reconcile_khen_etfi_kind";
import { KhenEtfiOutcomeTally } from "./application/refresh_khen_etfi_records";
import {
  KhenEtfiCountsSideBySide,
  countsSideBySide,
  doCountsMatch,
} from "./application/khen_etfi_counts_side_by_side";
import { planKhenEtfiFirstSync, runKhenEtfiFirstSync } from "./application/run_khen_etfi_first_sync";
import { runNightlyKhenEtfiReconciliation } from "./application/run_nightly_khen_etfi_reconciliation";
import { KhenEtfiCallPacer } from "./core/khen_etfi_call_pacer";
import { KhenEtfiCoreClient } from "./core/khen_etfi_core_client";
import { KHEN_ETFI_SYNC_KINDS } from "./domain/khen_etfi_record";

const REQUIRED_ENVIRONMENT = [
  "HASURA_SERVER",
  "HASURA_ADMIN_SECRET",
  "KHEN_ETFI_CORE_URL",
  "KHEN_ETFI_INTEGRATION_KEY",
] as const;

const USAGE = "usage: scripts/khen_etfi_sync.sh first-sync|reconcile [--dry-run]";

const EXIT_OK = 0;
const EXIT_NOT_IN_SYNC = 1;
const EXIT_USAGE = 2;

export async function runKhenEtfiSyncCommand(
  args: string[],
  { pacer = new KhenEtfiCallPacer() }: { pacer?: KhenEtfiCallPacer } = {},
): Promise<number> {
  const [command, ...flags] = args;
  const isDryRun = flags.includes("--dry-run");
  const unsetNames = REQUIRED_ENVIRONMENT.filter((name) => !process.env[name]);

  if (command !== "first-sync" && command !== "reconcile") {
    console.error(USAGE);

    return EXIT_USAGE;
  }

  if (unsetNames.length > 0) {
    console.error(`Set ${unsetNames.join(", ")} first.\n${USAGE}`);

    return EXIT_USAGE;
  }

  const core = KhenEtfiCoreClient.fromSecrets({ pacer });

  await assertKhenEtfiCoreAnswers(core);

  if (command === "first-sync") {
    return isDryRun ? printFirstSyncPlan(core) : firstSyncAndPrintReport(core);
  }

  return isDryRun ? checkEveryKindAndPrintDifferences(core) : reconcileAndPrintReport(core);
}

async function assertKhenEtfiCoreAnswers(core: KhenEtfiCoreClient): Promise<void> {
  await core.counts();
}

async function printFirstSyncPlan(core: KhenEtfiCoreClient): Promise<number> {
  const { steps, counts } = await planKhenEtfiFirstSync({ core });

  console.log("Dry run: nothing is sent or recorded. Records each step would send:");
  steps.forEach(({ name, records }) => console.log(`  ${name.padEnd(20)} ${records}`));
  printCounts(counts);

  return EXIT_OK;
}

async function firstSyncAndPrintReport(core: KhenEtfiCoreClient): Promise<number> {
  const { outcomes, counts } = await runKhenEtfiFirstSync({ eventTime: DateTime.now(), core });

  printOutcomes(outcomes);
  printCounts(counts);

  return countsMatch(counts) && !anyFailedOrRefused(outcomes) ? EXIT_OK : EXIT_NOT_IN_SYNC;
}

async function checkEveryKindAndPrintDifferences(core: KhenEtfiCoreClient): Promise<number> {
  console.log("Dry run: checks each kind without refreshing or resending anything.");
  let differencesFound = false;

  for (const kind of KHEN_ETFI_SYNC_KINDS) {
    const { missing, stale, extra } = await reconcileRunDifferencesOf(kind, { core, afterResend: false });

    differencesFound ||= missing.length + stale.length + extra.length > 0;
    console.log(`  ${kind.padEnd(10)} missing ${missing.length}, stale ${stale.length}, extra ${extra.length}`);
  }

  printCounts(await countsSideBySide(core));

  return differencesFound ? EXIT_NOT_IN_SYNC : EXIT_OK;
}

async function reconcileAndPrintReport(core: KhenEtfiCoreClient): Promise<number> {
  const { deletedCoreEventCount, kinds, sacramentDates } = await runNightlyKhenEtfiReconciliation({
    eventTime: DateTime.now(),
    core,
  });
  let differencesLeft = false;

  console.log(`Deleted ${deletedCoreEventCount} Khen Etfi messages received over 30 days ago.`);
  for (const kind of KHEN_ETFI_SYNC_KINDS) {
    const { refreshed, firstCheck, resent, secondCheck } = kinds[kind];
    const left = secondCheck.missing.length + secondCheck.stale.length + secondCheck.extra.length;

    differencesLeft ||= left > 0;
    console.log(
      `  ${kind.padEnd(10)} refreshed ${refreshed.applied}, missing ${firstCheck.missing.length},` +
      ` stale ${firstCheck.stale.length}, extra ${firstCheck.extra.length},` +
      ` resent ${resent.applied}, left after resend ${left}`,
    );
  }

  console.log(
    `  ${"sacraments".padEnd(10)} of the last 30 days: applied ${sacramentDates.applied},` +
    ` not applied ${sacramentDates.not_applied}, refused ${sacramentDates.refused},` +
    ` failed ${sacramentDates.failed}`,
  );
  printCounts(await countsSideBySide(core));

  const sacramentDatesNotResent = sacramentDates.failed + sacramentDates.refused > 0;

  return differencesLeft || sacramentDatesNotResent ? EXIT_NOT_IN_SYNC : EXIT_OK;
}

function printOutcomes(outcomes: KhenEtfiOutcomeTally): void {
  console.log("Answers from the Core:");
  Object.entries(outcomes).forEach(([kind, counts]) =>
    console.log(
      `  ${kind.padEnd(10)} applied ${counts.applied}, not applied ${counts.not_applied},` +
      ` waiting (202) ${counts.waiting}, refused ${counts.refused},` +
      ` failed after retries ${counts.failed}, nothing to send ${counts.not_sent}`,
    ));
}

function printCounts(counts: KhenEtfiCountsSideBySide): void {
  console.log(
    "Totals per kind, deleted included: Church Admin's records counted the Core's way (source)," +
    " the sync state, and GET /v1/integration/counts (core):",
  );
  Object.entries(counts).forEach(([kind, kindCounts]) => {
    const { source, syncState, core } = kindCounts;

    console.log(
      `  ${kind.padEnd(10)} source ${source}, sync state ${syncState}, core ${core}` +
      `${doCountsMatch(kindCounts) ? "" : "  <- differs"}`,
    );
  });
}

function countsMatch(counts: KhenEtfiCountsSideBySide): boolean {
  return Object.values(counts).every(doCountsMatch);
}

function anyFailedOrRefused(outcomes: KhenEtfiOutcomeTally): boolean {
  return Object.values(outcomes).some((counts) => counts.failed + counts.refused > 0);
}

if (require.main === module) {
  runKhenEtfiSyncCommand(process.argv.slice(2)).then(
    (exitCode) => {
      process.exitCode = exitCode;
    },
    (e) => {
      console.error(errorMessageOf(e));
      process.exitCode = EXIT_NOT_IN_SYNC;
    },
  );
}
