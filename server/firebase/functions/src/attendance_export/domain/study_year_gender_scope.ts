/** What a permission, a filter or a meeting is limited to; null means no limit. */
export interface StudyYearGenderScope {
  onlyStudyYear: number | null;
  onlyIsMale: boolean | null;
}

/** Null means not recorded. */
export interface PersonStudyYearAndGender {
  studyYear: number | null;
  isMale: boolean | null;
}

export const UNLIMITED_SCOPE: StudyYearGenderScope = {
  onlyStudyYear: null,
  onlyIsMale: null,
};

export function isInAnyScope(
  { studyYear, isMale }: PersonStudyYearAndGender,
  scopes: StudyYearGenderScope[],
): boolean {
  return scopes.some(({ onlyStudyYear, onlyIsMale }) =>
    (onlyStudyYear === null || onlyStudyYear === studyYear) &&
    (onlyIsMale === null || onlyIsMale === isMale)
  );
}

export function overlapsAnyScope(
  candidate: StudyYearGenderScope,
  scopes: StudyYearGenderScope[],
): boolean {
  return scopes.some((scope) =>
    isSameOrUnlimited(scope.onlyStudyYear, candidate.onlyStudyYear) &&
    isSameOrUnlimited(scope.onlyIsMale, candidate.onlyIsMale)
  );
}

function isSameOrUnlimited<T>(a: T | null, b: T | null): boolean {
  return a === null || b === null || a === b;
}
