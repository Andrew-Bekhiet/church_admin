import { DateTime } from "luxon";
import { z } from "zod";

const tableRow = z.record(z.string(), z.unknown()).nullable();

export type HasuraTableRow = Record<string, unknown>;

export type HasuraTableEvent = z.infer<typeof hasuraTableEvent>;

export const hasuraTableEvent = z.object({
  created_at: z.iso.datetime({ local: true, offset: true }),
  event: z.object({
    op: z.enum(["INSERT", "UPDATE", "DELETE", "MANUAL"]),
    data: z.object({ old: tableRow, new: tableRow }),
  }),
  table: z.object({ schema: z.string(), name: z.string() }),
  trigger: z.object({ name: z.string() }),
}).transform(({ created_at, event, table, trigger }) => ({
  eventTime: utcMillisecondInstantOf(created_at),
  op: event.op,
  oldRow: event.data.old as HasuraTableRow | null,
  newRow: event.data.new as HasuraTableRow | null,
  sourceTable: `${table.schema}.${table.name}`,
  triggerName: trigger.name,
}));

export function oldAndNewRowsOf(event: HasuraTableEvent): HasuraTableRow[] {
  return [event.oldRow, event.newRow].filter((row) => row !== null);
}

function utcMillisecondInstantOf(hasuraUtcTimestamp: string): DateTime {
  return DateTime.fromISO(hasuraUtcTimestamp, { zone: "utc" })
    .startOf("millisecond");
}
