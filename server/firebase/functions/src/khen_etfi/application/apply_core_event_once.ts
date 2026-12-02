import { CoreEvent, CoreEventOutcome } from "../domain/core_event";

export async function applyCoreEventOnce(
  event: CoreEvent,
): Promise<CoreEventOutcome> {
  switch (event.type) {
  default:
    return "ignored";
  }
}
