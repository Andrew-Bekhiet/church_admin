import { randomUUID } from "node:crypto";
import {
  KHEN_ETFI_CORE_COLLECTION_OF_KIND,
  KhenEtfiCoreClient,
  KhenEtfiReconcileRunConflict,
} from "../core/khen_etfi_core_client";
import { storedKhenEtfiSyncStateOf } from "../data/khen_etfi_sync_state";
import {
  KHEN_ETFI_SYNC_STATE_PAGE_SIZE,
  khenEtfiSyncStatePageAfter,
} from "../data/khen_etfi_sync_state_pages";
import { KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import { khenEtfiUpdatedAtText } from "../domain/khen_etfi_updated_at";
import {
  DEFAULT_KHEN_ETFI_CONCURRENCY,
  KhenEtfiOutcomeCounts,
  emptyKhenEtfiOutcomeTally,
  forEachConcurrently,
  outcomeOrLoggedFailure,
} from "./refresh_khen_etfi_records";
import { KhenEtfiSendOutcome } from "./record_and_send_current_record_to_khen_etfi";

export interface KhenEtfiKindDifferences {
  missing: string[];
  stale: string[];
  extra: string[];
}

export interface KhenEtfiKindReconciliation {
  firstCheck: KhenEtfiKindDifferences;
  resent: KhenEtfiOutcomeCounts;
  secondCheck: KhenEtfiKindDifferences;
}

export async function reconcileRunDifferencesOf(
  kind: KhenEtfiSyncKind,
  { core, afterResend }: { core: KhenEtfiCoreClient; afterResend: boolean },
): Promise<KhenEtfiKindDifferences> {
  const runId = randomUUID();
  const differences: KhenEtfiKindDifferences = { missing: [], stale: [], extra: [] };
  let page = await khenEtfiSyncStatePageAfter(kind, null);

  for (let isFirstPage = true; ; isFirstPage = false) {
    const nextPage = page.length < KHEN_ETFI_SYNC_STATE_PAGE_SIZE
      ? []
      : await khenEtfiSyncStatePageAfter(kind, page[page.length - 1].ref);
    const isLastPage = nextPage.length === 0;
    const answer = await core.reconcile({
      runId,
      kind,
      items: page.map(({ ref, updatedAt }) => ({ ref, updatedAt: khenEtfiUpdatedAtText(updatedAt) })),
      lastPage: isLastPage,
      afterResend: afterResend && isFirstPage,
    });

    differences.missing.push(...answer.missing);
    differences.stale.push(...answer.stale);
    differences.extra.push(...(answer.extra ?? []));

    if (isLastPage) return differences;

    page = nextPage;
  }
}

export async function reconcileKhenEtfiKind(
  kind: KhenEtfiSyncKind,
  { core, concurrency = DEFAULT_KHEN_ETFI_CONCURRENCY }: {
    core: KhenEtfiCoreClient;
    concurrency?: number;
  },
): Promise<KhenEtfiKindReconciliation> {
  try {
    return await reconcileKindOnce(kind, core, concurrency);
  } catch (e) {
    if (!(e instanceof KhenEtfiReconcileRunConflict)) throw e;

    console.warn("The Khen Etfi Core refused a reconcile run, starting the kind over", { kind });

    return reconcileKindOnce(kind, core, concurrency);
  }
}

async function reconcileKindOnce(
  kind: KhenEtfiSyncKind,
  core: KhenEtfiCoreClient,
  concurrency: number,
): Promise<KhenEtfiKindReconciliation> {
  const firstCheck = await reconcileRunDifferencesOf(kind, { core, afterResend: false });

  if (firstCheck.extra.length > 0) {
    console.warn("The Khen Etfi Core holds records Church Admin never sent", {
      kind,
      refs: firstCheck.extra,
    });
  }

  const resent = emptyKhenEtfiOutcomeTally()[kind];
  const refsToResend = [...new Set([...firstCheck.missing, ...firstCheck.stale])];

  await forEachConcurrently(refsToResend, concurrency, async (ref) => {
    resent[await outcomeOrLoggedFailure(kind, ref, () => resendStoredRecord(kind, ref, core))]++;
  });

  const secondCheck = await reconcileRunDifferencesOf(kind, { core, afterResend: true });
  const differencesLeft = secondCheck.missing.length + secondCheck.stale.length +
    secondCheck.extra.length;

  if (differencesLeft > 0) {
    console.warn("Differences with the Khen Etfi Core remain after resending", {
      kind,
      ...secondCheck,
    });
  }

  return { firstCheck, resent, secondCheck };
}

async function resendStoredRecord(
  kind: KhenEtfiSyncKind,
  ref: string,
  core: KhenEtfiCoreClient,
): Promise<KhenEtfiSendOutcome> {
  const stored = await storedKhenEtfiSyncStateOf(kind, ref);

  if (stored === null) return "not_sent";

  return core.putRecord(KHEN_ETFI_CORE_COLLECTION_OF_KIND[kind], ref, {
    ...(stored.payload as object),
    updated_at: khenEtfiUpdatedAtText(stored.updatedAt),
  });
}
