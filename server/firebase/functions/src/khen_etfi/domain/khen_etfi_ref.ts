const KHEN_ETFI_REF_PATTERN = /^[A-Za-z0-9_.:-]{1,128}$/;

export function isValidKhenEtfiRef(ref: string): boolean {
  return KHEN_ETFI_REF_PATTERN.test(ref);
}

export function assertValidKhenEtfiRef(ref: string): string {
  if (!isValidKhenEtfiRef(ref)) {
    throw new RangeError(`Not a valid Khen Etfi ref: ${JSON.stringify(ref)}`);
  }

  return ref;
}

export const SERVICE_COHORT_REF_PREFIX = "svc:";
export const GROUP_COHORT_REF_PREFIX = "grp:";
export const CLASS_COHORT_REF_PREFIX = "cls:";
export const MEMBERSHIP_REF_PREFIX = "m:";
export const CLASS_MEMBERSHIP_REF_PREFIX = `${MEMBERSHIP_REF_PREFIX}${CLASS_COHORT_REF_PREFIX}`;
export const SERVANT_ASSIGNMENT_REF_PREFIX = "s:";
export const PRIEST_ASSIGNMENT_REF_PREFIX = "p:";
export const CHURCH_WIDE_SERVANT_ASSIGNMENT_REF_PREFIX = "cw:";

export function personRef(personId: string): string {
  return assertValidKhenEtfiRef(personId);
}

export function serviceCohortRef(serviceId: string): string {
  return assertValidKhenEtfiRef(`${SERVICE_COHORT_REF_PREFIX}${serviceId}`);
}

export function groupCohortRef(groupId: string): string {
  return assertValidKhenEtfiRef(`${GROUP_COHORT_REF_PREFIX}${groupId}`);
}

export function classCohortRef(classId: string): string {
  return assertValidKhenEtfiRef(`${CLASS_COHORT_REF_PREFIX}${classId}`);
}

export function userRef(authId: string): string {
  return assertValidKhenEtfiRef(authId);
}

export function membershipRef(cohortRef: string, personId: string): string {
  return assertValidKhenEtfiRef(`${MEMBERSHIP_REF_PREFIX}${cohortRef}:${personId}`);
}

export function servantAssignmentRef(permissionId: string): string {
  return assertValidKhenEtfiRef(`${SERVANT_ASSIGNMENT_REF_PREFIX}${permissionId}`);
}

export function priestAssignmentRef(uid: string): string {
  return assertValidKhenEtfiRef(`${PRIEST_ASSIGNMENT_REF_PREFIX}${uid}`);
}

export function churchWideServantAssignmentRefPrefixOf(uid: string): string {
  return `${CHURCH_WIDE_SERVANT_ASSIGNMENT_REF_PREFIX}${uid}:`;
}

export function churchWideServantAssignmentRef(uid: string, cohortRef: string): string {
  return assertValidKhenEtfiRef(`${churchWideServantAssignmentRefPrefixOf(uid)}${cohortRef}`);
}

export function permissionIdOfServantAssignmentRef(ref: string): string | null {
  return ref.startsWith(SERVANT_ASSIGNMENT_REF_PREFIX)
    ? ref.slice(SERVANT_ASSIGNMENT_REF_PREFIX.length)
    : null;
}

export function churchWideAssignmentOfRef(
  ref: string,
): { uid: string; cohortRef: string | null } | null {
  if (ref.startsWith(PRIEST_ASSIGNMENT_REF_PREFIX)) {
    return { uid: ref.slice(PRIEST_ASSIGNMENT_REF_PREFIX.length), cohortRef: null };
  }

  const [, uid, cohortRef] = ref.startsWith(CHURCH_WIDE_SERVANT_ASSIGNMENT_REF_PREFIX)
    ? /^([^:]+):(.+)$/.exec(ref.slice(CHURCH_WIDE_SERVANT_ASSIGNMENT_REF_PREFIX.length)) ?? []
    : [];

  return uid === undefined ? null : { uid, cohortRef };
}
