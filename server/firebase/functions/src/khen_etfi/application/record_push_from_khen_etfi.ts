import { recordCoreEventWithChangesUnlessRecorded } from "../data/khen_etfi_core_events_inbox";
import { CoreEvent, CoreEventOutcome } from "../domain/core_event";
import { pushRequested } from "../domain/khen_etfi_push";

export async function recordPushFromKhenEtfi(
  event: CoreEvent,
): Promise<CoreEventOutcome> {
  if (!pushRequested.safeParse(event.data).success) return "malformed";

  return recordCoreEventWithChangesUnlessRecorded(event, null, {
    operationName: "recordKhenEtfiPush",
  });
}
