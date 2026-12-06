export const FIRST_CORE_STUDY_YEAR = 1;
export const LAST_CORE_STUDY_YEAR = 18;

export function khenEtfiStudyYearOf(
  studyYearOrder: number | null,
): number | null {
  if (
    studyYearOrder === null ||
    studyYearOrder < FIRST_CORE_STUDY_YEAR ||
    studyYearOrder > LAST_CORE_STUDY_YEAR
  ) {
    return null;
  }

  return studyYearOrder;
}

export function khenEtfiStudyYearOfSingleYearRange(
  fromOrder: number | null,
  toOrder: number | null,
): number | null {
  return fromOrder !== null && fromOrder === toOrder
    ? khenEtfiStudyYearOf(fromOrder)
    : null;
}

export function canCoreHoldScopeStudyYear(studyYearOrder: number | null): boolean {
  return studyYearOrder === null ||
    (studyYearOrder >= FIRST_CORE_STUDY_YEAR && studyYearOrder <= LAST_CORE_STUDY_YEAR);
}
