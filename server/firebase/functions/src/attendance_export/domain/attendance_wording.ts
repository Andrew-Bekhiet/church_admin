import { StudyYear } from "./attendance_records";

export const NOT_RECORDED = "-";
export const COMMUNION = "✓";
export const NOT_VISIBLE = "غير متاح";
export const ALL_STUDY_YEARS = "كل السنوات الدراسية";
export const NO_STUDY_YEAR = "بدون سنة دراسية";

export function personGenderLabel(isMale: boolean | null): string {
  if (isMale === null) return "غير محدد";

  return isMale ? "ذكر" : "أنثى";
}

export function groupGenderLabel(isMale: boolean | null): string {
  if (isMale === null) return "بنين و بنات";

  return isMale ? "بنين" : "بنات";
}

export function groupGendersLabel(genders: (boolean | null)[]): string {
  if (genders.length === 0) return "";

  const [firstGender, ...otherGenders] = new Set(genders);

  return groupGenderLabel(otherGenders.length === 0 ? firstGender : null);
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
