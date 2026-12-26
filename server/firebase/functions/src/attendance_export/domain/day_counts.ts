import { type Attendee } from "./attendance_report";

export function attendanceCountOn(day: string, attendees: Attendee[]): number {
  return attendees.filter(({ attendanceByDay }) => attendanceByDay.has(day)).length;
}

/** Null when the caller may not see the communions of any of these people. */
export function communionCountOn(day: string, attendees: Attendee[]): number | null {
  const visible = attendees.filter(({ communionDays }) => communionDays !== null);

  return visible.length === 0
    ? null
    : visible.filter(({ communionDays }) => communionDays?.has(day)).length;
}
