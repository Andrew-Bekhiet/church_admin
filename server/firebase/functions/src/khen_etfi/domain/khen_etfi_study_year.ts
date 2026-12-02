const FIRST_PRIMARY_YEAR = 1;
const LAST_CORE_UNIVERSITY_YEAR = 18;

export function khenEtfiStudyYearOf(
  studyYearOrder: number | null,
): number | null {
  if (
    studyYearOrder === null ||
    studyYearOrder < FIRST_PRIMARY_YEAR ||
    studyYearOrder > LAST_CORE_UNIVERSITY_YEAR
  ) {
    return null;
  }

  return studyYearOrder;
}

export function khenEtfiStudyYearOfRange(
  fromOrder: number | null,
  toOrder: number | null,
): number | null {
  return fromOrder !== null && fromOrder === toOrder
    ? khenEtfiStudyYearOf(fromOrder)
    : null;
}
