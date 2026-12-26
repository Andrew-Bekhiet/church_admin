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
