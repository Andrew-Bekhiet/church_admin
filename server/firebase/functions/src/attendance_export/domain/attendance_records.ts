import { StudyYearGenderScope } from "./study_year_gender_scope";

export interface ExportedMeeting {
  id: string;
  name: string;
  isArchived: boolean;
  groupId: string | null;
  serviceId: string | null;
  serviceStudyYear: number | null;
  serviceGender: boolean | null;
}

export function scopeOf(meeting: ExportedMeeting): StudyYearGenderScope {
  return {
    studyYear: meeting.serviceStudyYear,
    isMale: meeting.serviceGender,
  };
}

export interface StudyYear {
  order: number;
  name: string;
}

export interface RosterRow {
  personId: string;
  asServant: boolean;
  name: string;
  gender: boolean | null;
  studyYearId: number | null;
}

export interface AttendanceRow {
  personId: string;
  asServant: boolean;
  datetime: string;
  day: string;
  recordedByUser: { name: string } | null;
}

export interface VisiblePersonRow {
  id: string;
  name: string;
  gender: boolean | null;
  studyYearId: number | null;
  kodasHistory: { dayId: string }[];
}

export interface ServantAccountRow {
  personId: string;
  name: string;
  adminOn: {
    serviceStudyYear: number | null;
    serviceGender: boolean | null;
  }[];
}

export interface AttendanceRecords {
  heldDays: string[];
  roster: RosterRow[];
  attendance: AttendanceRow[];
  visiblePersons: VisiblePersonRow[];
  servantAccounts: ServantAccountRow[];
  studyYears: StudyYear[];
}
