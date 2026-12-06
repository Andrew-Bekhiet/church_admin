import { recordCoreEventWithChangesUnlessRecorded } from "../data/khen_etfi_core_events_inbox";
import { pushRecordedWithTheEvent } from "../data/khen_etfi_pushes";
import { CoreEvent, CoreEventOutcome } from "../domain/core_event";
import { pushRequested } from "../domain/khen_etfi_push";

export async function recordPushFromKhenEtfi(
  event: CoreEvent,
): Promise<CoreEventOutcome> {
  const parsedPush = pushRequested.safeParse(event.data);

  if (!parsedPush.success) return "malformed";

  return recordCoreEventWithChangesUnlessRecorded(
    event,
    null,
    pushRecordedWithTheEvent(event.id, parsedPush.data),
  );
}
