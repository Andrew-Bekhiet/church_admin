import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import { ExportedMeeting } from "../domain/exported_meeting";

export async function fetchExportedMeetingAsUser(
  uid: string,
  meetingId: string,
): Promise<ExportedMeeting | null> {
  const response = await makeGraphqlRequest({
    query: `
      query attendanceExportMeeting($meetingId: uuid!) {
        historyMeetingsByPk(id: $meetingId) {
          id
          name
          isArchived
          groupId
          serviceId
          serviceStudyYear
          serviceGender
        }
      }
    `,
    variables: { meetingId },
    operationName: "attendanceExportMeeting",
    asUser: uid,
    asRole: "user",
  });

  return dataOrThrow(response).historyMeetingsByPk;
}
