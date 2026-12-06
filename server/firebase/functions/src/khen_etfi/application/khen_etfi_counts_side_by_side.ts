import {
  KHEN_ETFI_CORE_COLLECTION_OF_KIND,
  KhenEtfiCoreClient,
} from "../core/khen_etfi_core_client";
import { khenEtfiSourceRowCountsByKind } from "../data/khen_etfi_source_row_counts";
import {
  allKhenEtfiSyncStateEntriesOf,
  khenEtfiSyncStateRowCountsByKind,
} from "../data/khen_etfi_sync_state_pages";
import { KHEN_ETFI_SYNC_KINDS, KhenEtfiSyncKind } from "../domain/khen_etfi_record";
import { KHEN_ETFI_REFRESH_STEPS_IN_FIRST_SYNC_ORDER } from "./khen_etfi_refresh_steps";

export interface KhenEtfiKindCounts {
  source: number;
  syncState: number;
  core: number;
}

export type KhenEtfiCountsSideBySide = Record<KhenEtfiSyncKind, KhenEtfiKindCounts>;

export async function countsSideBySide(core: KhenEtfiCoreClient): Promise<KhenEtfiCountsSideBySide> {
  const sourceRows = await khenEtfiSourceRowCountsByKind();
  const syncState = await khenEtfiSyncStateRowCountsByKind();
  const coreCounts = await core.counts();
  const counts: Partial<KhenEtfiCountsSideBySide> = {};

  for (const kind of KHEN_ETFI_SYNC_KINDS) {
    counts[kind] = {
      source: sourceRows[kind] + await sentRefsGoneFromChurchAdminCountOf(kind),
      syncState: syncState[kind],
      core: coreCounts[KHEN_ETFI_CORE_COLLECTION_OF_KIND[kind]],
    };
  }

  return counts as KhenEtfiCountsSideBySide;
}

export function doCountsMatch({ source, syncState, core }: KhenEtfiKindCounts): boolean {
  return source === syncState && syncState === core;
}

async function sentRefsGoneFromChurchAdminCountOf(kind: KhenEtfiSyncKind): Promise<number> {
  const currentRefs = new Set<string>();

  for (const step of KHEN_ETFI_REFRESH_STEPS_IN_FIRST_SYNC_ORDER.filter((s) => s.kind === kind)) {
    (await step.currentRefs()).forEach((ref) => currentRefs.add(ref));
  }

  return (await allKhenEtfiSyncStateEntriesOf(kind))
    .filter((entry) => !currentRefs.has(entry.ref))
    .length;
}
