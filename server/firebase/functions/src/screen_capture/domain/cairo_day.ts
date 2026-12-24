import { DateTime } from "luxon";
import { cairoTimeAt } from "../../fingerprint/domain/cairo_wall_clock";

export interface CairoDay {
  start: DateTime<true>;
  nextDayStart: DateTime<true>;
}

export function cairoDayOf(isoInstant: string): CairoDay {
  const instant = DateTime.fromISO(isoInstant);

  if (!instant.isValid) {
    throw new RangeError(`Not an instant: ${instant.invalidExplanation}`);
  }

  const start = cairoTimeAt(instant).startOf("day");

  return { start, nextDayStart: start.plus({ days: 1 }).startOf("day") };
}
