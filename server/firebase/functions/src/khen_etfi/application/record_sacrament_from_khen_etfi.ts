import { DateTime } from "luxon";
import { z } from "zod";
import { isPersonStillHeld } from "../data/is_person_still_held";
import { khenEtfiAccountUid } from "../data/khen_etfi_account";
import { recordCoreEventWithChangesUnlessRecorded } from "../data/khen_etfi_core_events_inbox";
import { CoreEvent, CoreEventOutcome } from "../domain/core_event";
import { KhenEtfiSacramentKind } from "../domain/khen_etfi_sacrament";

const sacramentRecorded = z.object({
  person_ref: z.string(),
  kind: z.enum(["confession", "communion"]),
  date: z.iso.date(),
});

const HISTORY_TABLE_BY_KIND: Record<
  KhenEtfiSacramentKind,
  { graphqlName: string; dayAndPersonConstraint: string }
> = {
  confession: {
    graphqlName: "HistoryConfessionHistory",
    dayAndPersonConstraint: "confession_history_day_id_person_id_key",
  },
  communion: {
    graphqlName: "HistoryKodasHistory",
    dayAndPersonConstraint: "kodas_history_day_id_person_id_key",
  },
};

export async function recordSacramentFromKhenEtfi(
  event: CoreEvent,
  now: DateTime,
): Promise<CoreEventOutcome> {
  const parsed = sacramentRecorded.safeParse(event.data);

  if (!parsed.success) return "malformed";

  const { person_ref: personRef, kind, date } = parsed.data;

  if (!(await isPersonStillHeld(personRef))) return "ignored";

  const historyTable = HISTORY_TABLE_BY_KIND[kind];
  const recorded = await recordCoreEventWithChangesUnlessRecorded(event, now, {
    operationName: "recordKhenEtfiSacrament",
    variableDefinitions: `
      $day: HistoryAttendanceDaysInsertInput!
      $sacrament: ${historyTable.graphqlName}InsertInput!
    `,
    fields: `
      insertHistoryAttendanceDaysOne(
        object: $day
        onConflict: { constraint: attendance_days_pkey, updateColumns: [] }
      ) {
        day
      }
      insert${historyTable.graphqlName}One(
        object: $sacrament
        onConflict: { constraint: ${historyTable.dayAndPersonConstraint}, updateColumns: [] }
      ) {
        id
      }
    `,
    variables: {
      day: { day: date },
      sacrament: {
        dayId: date,
        personId: personRef,
        recordedBy: await khenEtfiAccountUid(),
      },
    },
  });

  return recorded === "recorded" ? "applied" : "already_applied";
}
