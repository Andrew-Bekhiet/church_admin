import { errorMessageOf } from "../../platform/pure/error_message_of";
import { allKhenEtfiSyncStateEntriesOf } from "../data/khen_etfi_sync_state_pages";
import { KHEN_ETFI_SYNC_KINDS, KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import {
  KHEN_ETFI_REFRESH_STEPS_IN_FIRST_SYNC_ORDER,
  KhenEtfiRefreshStep,
} from "./khen_etfi_refresh_steps";
import { KhenEtfiSendOutcome, KhenEtfiSendRequest } from "./record_and_send_current_record_to_khen_etfi";

export const DEFAULT_KHEN_ETFI_CONCURRENCY = 4;

export type KhenEtfiRecordOutcome = KhenEtfiSendOutcome | "failed";

export type KhenEtfiOutcomeCounts = Record<KhenEtfiRecordOutcome, number>;

export type KhenEtfiOutcomeTally = Record<KhenEtfiSyncKind | "sacraments", KhenEtfiOutcomeCounts>;

const RECORD_OUTCOMES: readonly KhenEtfiRecordOutcome[] = [
  "applied",
  "not_applied",
  "waiting",
  "refused",
  "not_sent",
  "failed",
];

export function emptyKhenEtfiOutcomeTally(): KhenEtfiOutcomeTally {
  const noOutcomes = () =>
    Object.fromEntries(RECORD_OUTCOMES.map((outcome) => [outcome, 0])) as KhenEtfiOutcomeCounts;

  return Object.fromEntries(
    [...KHEN_ETFI_SYNC_KINDS, "sacraments"].map((kind) => [kind, noOutcomes()]),
  ) as KhenEtfiOutcomeTally;
}

export interface PlannedKhenEtfiRecord {
  ref: string;
  isCurrent: boolean;
}

export interface PlannedKhenEtfiRefreshStep {
  step: KhenEtfiRefreshStep;
  records: PlannedKhenEtfiRecord[];
}

export async function planKhenEtfiRefreshOf(
  kind: KhenEtfiSyncKind,
): Promise<PlannedKhenEtfiRefreshStep[]> {
  const sentRefsNotYetDeleted = (await allKhenEtfiSyncStateEntriesOf(kind))
    .filter((entry) => !entry.sentAsDeleted)
    .map((entry) => entry.ref);
  const planned: PlannedKhenEtfiRefreshStep[] = [];

  for (const step of KHEN_ETFI_REFRESH_STEPS_IN_FIRST_SYNC_ORDER.filter((s) => s.kind === kind)) {
    const currentRefs = await step.currentRefs();
    const current = new Set(currentRefs);
    const goneRefs = sentRefsNotYetDeleted.filter((ref) => step.holdsSentRef(ref) && !current.has(ref));

    planned.push({
      step,
      records: [
        ...currentRefs.map((ref) => ({ ref, isCurrent: true })),
        ...goneRefs.map((ref) => ({ ref, isCurrent: false })),
      ],
    });
  }

  return planned;
}

export async function refreshKhenEtfiRecordsOf(
  kind: KhenEtfiSyncKind,
  { request, tally, concurrency = DEFAULT_KHEN_ETFI_CONCURRENCY }: {
    request: KhenEtfiSendRequest;
    tally: KhenEtfiOutcomeTally;
    concurrency?: number;
  },
): Promise<void> {
  for (const { step, records } of await planKhenEtfiRefreshOf(kind)) {
    await forEachConcurrently(records, concurrency, async ({ ref, isCurrent }) => {
      const outcome = await outcomeOrLoggedFailure(kind, ref, () => step.sendRef(ref, isCurrent, request));

      tally[kind][outcome]++;
    });
  }
}

export async function outcomeOrLoggedFailure<Outcome>(
  kind: KhenEtfiSyncKind | "sacraments",
  ref: string,
  send: () => Promise<Outcome>,
): Promise<Outcome | "failed"> {
  try {
    return await send();
  } catch (e) {
    console.error("Failed to send a record to Khen Etfi", {
      kind,
      ref,
      message: errorMessageOf(e),
    });

    return "failed";
  }
}

export async function forEachConcurrently<Item>(
  items: readonly Item[],
  concurrency: number,
  work: (item: Item) => Promise<void>,
): Promise<void> {
  let nextIndex = 0;
  const worker = async () => {
    while (nextIndex < items.length) {
      const item = items[nextIndex++];

      await work(item);
    }
  };

  await Promise.all(Array.from({ length: Math.min(concurrency, items.length) }, worker));
}
