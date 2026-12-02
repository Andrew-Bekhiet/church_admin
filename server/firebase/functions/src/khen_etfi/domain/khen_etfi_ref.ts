const KHEN_ETFI_REF_PATTERN = /^[A-Za-z0-9_.:-]{1,128}$/;

export function assertValidKhenEtfiRef(ref: string): string {
  if (!KHEN_ETFI_REF_PATTERN.test(ref)) {
    throw new RangeError(`Not a valid Khen Etfi ref: ${JSON.stringify(ref)}`);
  }

  return ref;
}

export function personRef(personId: string): string {
  return assertValidKhenEtfiRef(personId);
}

export function serviceCohortRef(serviceId: string): string {
  return assertValidKhenEtfiRef(`svc:${serviceId}`);
}

export function groupCohortRef(groupId: string): string {
  return assertValidKhenEtfiRef(`grp:${groupId}`);
}

export function classCohortRef(classId: string): string {
  return assertValidKhenEtfiRef(`cls:${classId}`);
}
