import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { khenEtfiBotUid } from "../data/khen_etfi_bot";
import { sacramentDatesOfEveryPersonExceptRecordedBy } from "../data/khen_etfi_source_records";
import { KhenEtfiSacramentDate } from "../domain/khen_etfi_sacrament";
import {
  KhenEtfiOutcomeCounts,
  forEachConcurrently,
  outcomeOrLoggedFailure,
} from "./refresh_khen_etfi_records";
import { sendSacramentDatesToKhenEtfi } from "./send_sacrament_dates_to_khen_etfi";

interface SacramentDatesSendRequest {
  core: KhenEtfiCoreClient;
  counts: KhenEtfiOutcomeCounts;
  concurrency: number;
}

export async function sacramentDatesNotRecordedByKhenEtfi(
  { onOrAfterDay }: { onOrAfterDay: string | null },
): Promise<Map<string, KhenEtfiSacramentDate[]>> {
  return sacramentDatesOfEveryPersonExceptRecordedBy(await khenEtfiBotUid(), { onOrAfterDay });
}

export async function sendEverySacramentDateNotRecordedByKhenEtfi(
  request: SacramentDatesSendRequest,
): Promise<void> {
  await sendEachPersonsSacramentDates(await sacramentDatesNotRecordedByKhenEtfi({ onOrAfterDay: null }), request);
}

export async function sendSacramentDatesNotRecordedByKhenEtfiOnOrAfter(
  day: string,
  request: SacramentDatesSendRequest,
): Promise<void> {
  await sendEachPersonsSacramentDates(await sacramentDatesNotRecordedByKhenEtfi({ onOrAfterDay: day }), request);
}

async function sendEachPersonsSacramentDates(
  datesByPerson: Map<string, KhenEtfiSacramentDate[]>,
  { core, counts, concurrency }: SacramentDatesSendRequest,
): Promise<void> {
  await forEachConcurrently([...datesByPerson.entries()], concurrency, async ([personId, sacraments]) => {
    const outcomes = await outcomeOrLoggedFailure(
      "sacraments",
      personId,
      () => sendSacramentDatesToKhenEtfi({ personId, sacraments, core }),
    );

    for (const outcome of outcomes === "failed" ? [outcomes] : outcomes) {
      counts[outcome]++;
    }
  });
}
