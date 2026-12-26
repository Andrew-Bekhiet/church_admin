import { DateTime } from "luxon";
import { cairoTimeOf } from "../../cairo_time";

const MILLIS_PER_DAY = 24 * 60 * 60 * 1000;
const EXCEL_SERIAL_OF_UNIX_EPOCH = 25569;

/** Excel has no time zones: every date and time is written as the Cairo wall clock. */
export function excelSerialOfDay(isoDay: string): number {
  return DateTime.fromISO(isoDay, { zone: "utc" }).toMillis() / MILLIS_PER_DAY +
    EXCEL_SERIAL_OF_UNIX_EPOCH;
}

export function excelTimeOfDay(isoInstant: string): number {
  const { hour, minute, second } = cairoTimeOf(isoInstant);

  return (hour * 3600 + minute * 60 + second) * 1000 / MILLIS_PER_DAY;
}

export function excelSerialOfInstant(isoInstant: string): number {
  return excelSerialOfDay(cairoTimeOf(isoInstant).toISODate()) +
    excelTimeOfDay(isoInstant);
}

export function longArabicDate(isoDay: string): string {
  return DateTime.fromISO(isoDay, { zone: "utc" })
    .reconfigure({ locale: "ar-EG", numberingSystem: "latn" })
    .toFormat("d MMMM yyyy");
}
