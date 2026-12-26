export interface StudyYearGenderScope {
  studyYear: number | null;
  isMale: boolean | null;
}

export const UNLIMITED_SCOPE: StudyYearGenderScope = {
  studyYear: null,
  isMale: null,
};

export function isInAnyScope(
  person: StudyYearGenderScope,
  scopes: StudyYearGenderScope[],
): boolean {
  return scopes.some((scope) =>
    (scope.studyYear === null || scope.studyYear === person.studyYear) &&
    (scope.isMale === null || scope.isMale === person.isMale)
  );
}

export function overlapsAnyScope(
  candidate: StudyYearGenderScope,
  scopes: StudyYearGenderScope[],
): boolean {
  return scopes.some((scope) =>
    isSameOrUnlimited(scope.studyYear, candidate.studyYear) &&
    isSameOrUnlimited(scope.isMale, candidate.isMale)
  );
}

function isSameOrUnlimited<T>(a: T | null, b: T | null): boolean {
  return a === null || b === null || a === b;
}
