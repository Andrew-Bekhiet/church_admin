import { KhenEtfiCoreClient } from "../core/khen_etfi_core_client";
import { khenEtfiAccountUid } from "../data/khen_etfi_account";
import { sacramentDatesOfEveryPersonExceptRecordedBy } from "../data/khen_etfi_source_records";
import { KhenEtfiSacramentDate } from "../domain/khen_etfi_sacrament";
import {
  KhenEtfiOutcomeTally,
  forEachConcurrently,
  outcomeOrFailure,
} from "./refresh_khen_etfi_records";
import { sendSacramentDatesToKhenEtfi } from "./send_sacrament_dates_to_khen_etfi";

export async function sacramentDatesToSendToKhenEtfi(): Promise<Map<string, KhenEtfiSacramentDate[]>> {
  return sacramentDatesOfEveryPersonExceptRecordedBy(await khenEtfiAccountUid());
}

export async function sendEverySacramentDateToKhenEtfi({
  core,
  tally,
  concurrency,
}: {
  core: KhenEtfiCoreClient;
  tally: KhenEtfiOutcomeTally;
  concurrency: number;
}): Promise<void> {
  const datesByPerson = [...(await sacramentDatesToSendToKhenEtfi()).entries()];

  await forEachConcurrently(datesByPerson, concurrency, async ([personId, sacraments]) => {
    const outcomes = await outcomeOrFailure(
      "sacraments",
      personId,
      () => sendSacramentDatesToKhenEtfi({ personId, sacraments, core }),
    );

    for (const outcome of outcomes === "failed" ? [outcomes] : outcomes) {
      tally.sacraments[outcome]++;
    }
  });
}
