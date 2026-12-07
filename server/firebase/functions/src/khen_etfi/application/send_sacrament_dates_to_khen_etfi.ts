import { KhenEtfiCoreClient, KhenEtfiPutOutcome } from "../core/khen_etfi_core_client";
import { khenEtfiBotUid } from "../data/khen_etfi_bot";
import { HasuraTableEvent } from "../domain/hasura_table_event";
import { personRef } from "../domain/khen_etfi_ref";
import {
  KhenEtfiSacramentDate,
  KhenEtfiSacramentKind,
  sacramentDatesInCallSizedBatches,
  sacramentHistorySourceRow,
} from "../domain/khen_etfi_sacrament";

export async function sendSacramentDatesToKhenEtfi({
  personId,
  sacraments,
  core,
}: {
  personId: string;
  sacraments: KhenEtfiSacramentDate[];
  core: KhenEtfiCoreClient;
}): Promise<KhenEtfiPutOutcome[]> {
  const outcomes: KhenEtfiPutOutcome[] = [];

  for (const batch of sacramentDatesInCallSizedBatches(sacraments)) {
    outcomes.push(await core.putSacraments(personRef(personId), batch));
  }

  return outcomes;
}

function sendNewDateOfEventUnlessFromKhenEtfiAs(kind: KhenEtfiSacramentKind) {
  return async (event: HasuraTableEvent, core: KhenEtfiCoreClient): Promise<void> => {
    const isNewlyRecorded = event.oldRow === null && event.newRow !== null;

    if (!isNewlyRecorded) return;

    const recorded = sacramentHistorySourceRow.parse(event.newRow);
    const cameFromKhenEtfi = recorded.recorded_by === await khenEtfiBotUid();

    if (cameFromKhenEtfi) return;

    await sendSacramentDatesToKhenEtfi({
      personId: recorded.person_id,
      sacraments: [{ kind, date: recorded.day_id }],
      core,
    });
  };
}

export const sendNewConfessionDateOfEventUnlessFromKhenEtfi = sendNewDateOfEventUnlessFromKhenEtfiAs("confession");

export const sendNewCommunionDateOfEventUnlessFromKhenEtfi = sendNewDateOfEventUnlessFromKhenEtfiAs("communion");
