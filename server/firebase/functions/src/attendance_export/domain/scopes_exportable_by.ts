import { AdminOnEntry } from "../../auth/caller_manages_scopes";
import { ExportedMeeting, scopeOf } from "./attendance_records";
import {
  overlapsAnyScope,
  StudyYearGenderScope,
  UNLIMITED_SCOPE,
} from "./study_year_gender_scope";

export interface CallerGrants {
  permissions: string[];
  adminOn: AdminOnEntry[];
}

/** The study years and genders of this meeting the caller may take out of the app; empty when none. */
export function scopesExportableBy(
  { permissions, adminOn }: CallerGrants,
  meeting: ExportedMeeting,
): StudyYearGenderScope[] {
  if (permissions.includes("exportAllAttendance")) return [UNLIMITED_SCOPE];

  if (meeting.groupId !== null) {
    const canExportGroup = adminOn.some((entry) =>
      entry.adminOnGroup === meeting.groupId &&
      entry.groupAllowExportAttendance === true
    );

    return canExportGroup ? [UNLIMITED_SCOPE] : [];
  }

  return adminOn
    .filter((entry) =>
      entry.adminOnService === meeting.serviceId &&
      entry.serviceAllowExportAttendance === true
    )
    .map((entry) => ({
      onlyStudyYear: entry.serviceStudyYear ?? null,
      onlyIsMale: entry.serviceGender ?? null,
    }))
    .filter((scope) => overlapsAnyScope(scope, [scopeOf(meeting)]));
}
