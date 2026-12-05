const KHEN_ETFI_REF_PATTERN = /^[A-Za-z0-9_.:-]{1,128}$/;

export function assertValidKhenEtfiRef(ref: string): string {
  if (!KHEN_ETFI_REF_PATTERN.test(ref)) {
    throw new RangeError(`Not a valid Khen Etfi ref: ${JSON.stringify(ref)}`);
  }

  return ref;
}

export const SERVICE_COHORT_REF_PREFIX = "svc:";
export const GROUP_COHORT_REF_PREFIX = "grp:";
export const CLASS_COHORT_REF_PREFIX = "cls:";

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
