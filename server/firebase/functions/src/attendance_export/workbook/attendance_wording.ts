import { DateTime } from "luxon";
import { type StudyYear } from "../domain/attendance_records";
import {
  type AttendanceReport,
  type ReportedPerson,
  type Servant,
} from "../domain/attendance_report";

export const NOT_RECORDED = "-";
export const COMMUNION = "✓";
export const NOT_VISIBLE = "غير متاح";
export const ALL_STUDY_YEARS = "كل السنوات الدراسية";
const NO_STUDY_YEAR = "بدون سنة دراسية";

export function personGenderLabel(isMale: boolean | null): string {
  if (isMale === null) return "غير محدد";

  return isMale ? "ذكر" : "أنثى";
}

export function servedGenderLabel(isMale: boolean | null): string {
  if (isMale === null) return "بنين و بنات";

  return isMale ? "بنين" : "بنات";
}

export function servedGendersLabelOf({ servedScopes }: Servant): string {
  if (servedScopes.length === 0) return "";

  const [firstGender, ...otherGenders] = new Set(
    servedScopes.map(({ onlyIsMale }) => onlyIsMale),
  );

  return servedGenderLabel(otherGenders.length === 0 ? firstGender : null);
}

export function studyYearLabelOf({ studyYear }: ReportedPerson): string {
  return studyYear?.name ?? NO_STUDY_YEAR;
}

export function servedStudyYearsLabelOf(
  { servedScopes }: Servant,
  studyYears: StudyYear[],
): string {
  return studyYearNamesLabel(
    servedScopes.map(({ onlyStudyYear }) => onlyStudyYear),
    studyYears,
  );
}

/** A null order stands for every study year. */
export function studyYearNamesLabel(
  orders: (number | null)[],
  studyYears: StudyYear[],
): string {
  if (orders.includes(null)) return ALL_STUDY_YEARS;

  return studyYears
    .filter(({ order }) => orders.includes(order))
    .map(({ name }) => name)
    .join("، ");
}

export function periodLabelOf({
  request: { dayFrom, dayTo },
}: AttendanceReport): string {
  return dayFrom === dayTo
    ? longArabicDate(dayFrom)
    : `من ${longArabicDate(dayFrom)} إلى ${longArabicDate(dayTo)}`;
}

export function longArabicDate(isoDay: string): string {
  return DateTime.fromISO(isoDay, { zone: "utc" })
    .reconfigure({ locale: "ar-EG", numberingSystem: "latn" })
    .toFormat("d MMMM yyyy");
}
