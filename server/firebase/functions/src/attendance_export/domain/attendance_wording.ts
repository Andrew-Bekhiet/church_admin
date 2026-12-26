import { StudyYear } from "./attendance_records";
import { StudyYearGenderScope } from "./study_year_gender_scope";

export const ABSENT = "غ";
export const COMMUNION = "✓";
export const NOT_VISIBLE = "غير متاح";
export const ALL_STUDY_YEARS = "كل السنوات الدراسية";
export const NO_STUDY_YEAR = "بدون سنة دراسية";

export function personGenderLabel(isMale: boolean | null): string {
  if (isMale === null) return "غير محدد";

  return isMale ? "ذكر" : "أنثى";
}

export function servedGenderLabel(isMale: boolean | null): string {
  if (isMale === null) return "بنين و بنات";

  return isMale ? "بنين" : "بنات";
}

export function servedStudyYearsLabel(
  scopes: StudyYearGenderScope[],
  studyYears: StudyYear[],
): string {
  if (scopes.length === 0) return "";
  if (scopes.some(({ studyYear }) => studyYear === null)) return ALL_STUDY_YEARS;

  return studyYears
    .filter(({ order }) => scopes.some(({ studyYear }) => studyYear === order))
    .map(({ name }) => name)
    .join("، ");
}

export function servedGendersLabel(scopes: StudyYearGenderScope[]): string {
  if (scopes.length === 0) return "";

  const [firstGender, ...otherGenders] = new Set(
    scopes.map(({ isMale }) => isMale),
  );

  return servedGenderLabel(otherGenders.length === 0 ? firstGender : null);
}
