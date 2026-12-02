const LAST_CORE_STUDY_YEAR = 18;

export function khenEtfiStudyYearOf(
  studyYearOrder: number | null,
): number | null {
  if (studyYearOrder === null || studyYearOrder > LAST_CORE_STUDY_YEAR) {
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
