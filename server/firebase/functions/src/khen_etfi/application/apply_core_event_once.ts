import { DateTime } from "luxon";
import { isCoreEventRecorded } from "../data/khen_etfi_core_events_inbox";
import { CoreEvent, CoreEventOutcome } from "../domain/core_event";
import { PERSON_UPDATE_REQUESTED_TYPE } from "../domain/khen_etfi_person_update";
import { PUSH_SEND_TYPE } from "../domain/khen_etfi_push";
import { applyPersonUpdateFromKhenEtfi } from "./apply_person_update_from_khen_etfi";
import { recordPushFromKhenEtfi } from "./record_push_from_khen_etfi";
import { recordSacramentFromKhenEtfi } from "./record_sacrament_from_khen_etfi";

type CoreEventApplier = (event: CoreEvent, now: DateTime) => Promise<CoreEventOutcome>;

const APPLIER_BY_TYPE: ReadonlyMap<string, CoreEventApplier> = new Map([
  ["sacrament.recorded", recordSacramentFromKhenEtfi],
  [PERSON_UPDATE_REQUESTED_TYPE, applyPersonUpdateFromKhenEtfi],
  [PUSH_SEND_TYPE, recordPushFromKhenEtfi],
]);

export async function applyCoreEventOnce(
  event: CoreEvent,
  now: DateTime,
): Promise<CoreEventOutcome> {
  const apply = APPLIER_BY_TYPE.get(event.type);

  if (!apply) return "ignored";

  if (await isCoreEventRecorded(event.id)) return "already_recorded";

  return apply(event, now);
}
