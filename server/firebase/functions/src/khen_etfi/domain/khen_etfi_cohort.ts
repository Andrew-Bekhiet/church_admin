import {
  KhenEtfiRecord,
  deletedFlagOf,
  nameCutToCoreMaxLength,
} from "./khen_etfi_record";
import {
  classCohortRef,
  groupCohortRef,
  serviceCohortRef,
} from "./khen_etfi_ref";
import { khenEtfiStudyYearOfSingleYearRange } from "./khen_etfi_study_year";

export interface KhenEtfiCohortPayload {
  name: string;
  kind: "service" | "group" | "class";
  parent_ref: string | null;
  study_year: number | null;
  deleted?: true;
}

export interface ServiceRecord {
  id: string;
  name: string;
  studyYearFrom: number | null;
  studyYearTo: number | null;
  deleted: boolean;
}

export interface GroupRecord {
  id: string;
  name: string;
  deleted: boolean;
}

export interface ClassRecord {
  id: string;
  name: string;
  serviceId: string;
  studyYearFrom: number;
  studyYearTo: number;
  deleted: boolean;
}

export function serviceCohortOf(
  service: ServiceRecord,
): KhenEtfiRecord<KhenEtfiCohortPayload> {
  return {
    ref: serviceCohortRef(service.id),
    payload: {
      name: nameCutToCoreMaxLength(service.name),
      kind: "service",
      parent_ref: null,
      study_year: khenEtfiStudyYearOfSingleYearRange(
        service.studyYearFrom,
        service.studyYearTo,
      ),
      ...deletedFlagOf(service.deleted),
    },
  };
}

export function groupCohortOf(
  group: GroupRecord,
): KhenEtfiRecord<KhenEtfiCohortPayload> {
  return {
    ref: groupCohortRef(group.id),
    payload: {
      name: nameCutToCoreMaxLength(group.name),
      kind: "group",
      parent_ref: null,
      study_year: null,
      ...deletedFlagOf(group.deleted),
    },
  };
}

export function classCohortOf(
  schoolClass: ClassRecord,
): KhenEtfiRecord<KhenEtfiCohortPayload> {
  return {
    ref: classCohortRef(schoolClass.id),
    payload: {
      name: nameCutToCoreMaxLength(schoolClass.name),
      kind: "class",
      parent_ref: serviceCohortRef(schoolClass.serviceId),
      study_year: khenEtfiStudyYearOfSingleYearRange(
        schoolClass.studyYearFrom,
        schoolClass.studyYearTo,
      ),
      ...deletedFlagOf(schoolClass.deleted),
    },
  };
}
