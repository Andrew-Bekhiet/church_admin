import { DateTime } from "luxon";
import * as z from "zod";
import { StudyYearGenderScope } from "./study_year_gender_scope";

/** Seven hundred people over a daily year already make a workbook of half a million cells. */
const LONGEST_PERIOD_IN_DAYS = 366;
const EARLIEST_DAY = "2000-01-01";
const MOST_STUDY_YEARS = 100;

export const AttendanceExportRequestSchema = z
  .object({
    meetingId: z.uuid(),
    audience: z.enum(["onlyPersons", "onlyServants", "personsAndServants"]),
    dayFrom: z.iso.date(),
    dayTo: z.iso.date(),
    studyYears: z.array(z.int()).max(MOST_STUDY_YEARS).default([]),
    isMale: z.boolean().nullable().default(null),
  })
  .refine(({ dayFrom }) => dayFrom >= EARLIEST_DAY, {
    message: `dayFrom must not be before ${EARLIEST_DAY}`,
  })
  .refine(({ dayFrom, dayTo }) => dayFrom <= dayTo, {
    message: "dayFrom must not be after dayTo",
  })
  .refine(({ dayFrom, dayTo }) => daysInPeriod(dayFrom, dayTo) <= LONGEST_PERIOD_IN_DAYS, {
    message: `The period must not be longer than ${LONGEST_PERIOD_IN_DAYS} days`,
  });

export type AttendanceExportRequest = z.infer<
  typeof AttendanceExportRequestSchema
>;

export function includesPersons({ audience }: AttendanceExportRequest): boolean {
  return audience !== "onlyServants";
}

export function includesServants({ audience }: AttendanceExportRequest): boolean {
  return audience !== "onlyPersons";
}

export function chosenScopesOf({
  studyYears,
  isMale,
}: AttendanceExportRequest): StudyYearGenderScope[] {
  const includesAllStudyYears = studyYears.length === 0;

  return includesAllStudyYears
    ? [{ onlyStudyYear: null, onlyIsMale: isMale }]
    : studyYears.map((studyYear) => ({ onlyStudyYear: studyYear, onlyIsMale: isMale }));
}

function daysInPeriod(dayFrom: string, dayTo: string): number {
  return DateTime.fromISO(dayTo, { zone: "utc" })
    .diff(DateTime.fromISO(dayFrom, { zone: "utc" }), "days").days + 1;
}
