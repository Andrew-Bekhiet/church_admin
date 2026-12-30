import { dataOrThrow, makeGraphqlRequest } from "../../hasura_interface";
import {
  AttendanceExportRequest,
  includesPersons,
  includesServants,
} from "../domain/attendance_export_request";
import {
  AttendanceRecords,
  AttendanceRow,
  ExportedMeeting,
  heldDaysIn,
  RosterRow,
  ServantAccountRow,
  VisiblePersonRow,
} from "../domain/attendance_records";

type MeetingRecords = Pick<
  AttendanceRecords,
  "dayAttendanceCounts" | "roster" | "attendance" | "studyYears"
>;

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

export async function fetchAttendanceRecords(
  uid: string,
  meeting: ExportedMeeting,
  request: AttendanceExportRequest,
): Promise<AttendanceRecords> {
  const meetingRecords = await fetchMeetingRecordsAsUser(uid, request);
  const people = [...meetingRecords.roster, ...meetingRecords.attendance];
  const servantsIds = distinctPersonsIds(
    people.filter(({ asServant }) => asServant),
  );

  const [visiblePersons, servantAccounts] = await Promise.all([
    fetchPersonsAsUser(
      uid,
      distinctPersonsIds(people),
      heldDaysIn(meetingRecords),
    ),
    fetchServantAccounts(uid, servantsIds, meeting.serviceId),
  ]);

  return { ...meetingRecords, visiblePersons, servantAccounts };
}

async function fetchMeetingRecordsAsUser(
  uid: string,
  request: AttendanceExportRequest,
): Promise<MeetingRecords> {
  const asServantValues = [
    ...(includesPersons(request) ? [false] : []),
    ...(includesServants(request) ? [true] : []),
  ];
  const response = await makeGraphqlRequest({
    query: `
      query attendanceExportMeetingRecords(
        $meetingId: uuid!
        $dayFrom: date!
        $dayTo: date!
        $asServantValues: [Boolean!]!
      ) {
        historyMeetingDays(
          where: {
            meetingId: { _eq: $meetingId }
            day: { _gte: $dayFrom, _lte: $dayTo }
          }
          orderBy: [{ day: ASC }]
        ) {
          day
          studyYearId
          gender
          personsCount
        }
        historyMeetingRoster(
          where: {
            meetingId: { _eq: $meetingId }
            asServant: { _in: $asServantValues }
          }
        ) {
          personId
          asServant
          name
          gender
          studyYearId
        }
        historyAttendanceHistory(
          where: {
            meetingId: { _eq: $meetingId }
            day: { _gte: $dayFrom, _lte: $dayTo }
            asServant: { _in: $asServantValues }
          }
        ) {
          personId
          asServant
          datetime
          day
          recordedByUser {
            name
          }
        }
        studyYears(orderBy: [{ order: ASC }]) {
          order
          name
        }
      }
    `,
    variables: {
      meetingId: request.meetingId,
      dayFrom: request.dayFrom,
      dayTo: request.dayTo,
      asServantValues,
    },
    operationName: "attendanceExportMeetingRecords",
    asUser: uid,
    asRole: "user",
  });
  const data = dataOrThrow(response);

  return {
    dayAttendanceCounts: data.historyMeetingDays,
    roster: data.historyMeetingRoster,
    attendance: data.historyAttendanceHistory,
    studyYears: data.studyYears,
  };
}

async function fetchPersonsAsUser(
  uid: string,
  personsIds: string[],
  communionDays: string[],
): Promise<VisiblePersonRow[]> {
  const response = await makeGraphqlRequest({
    query: `
      query attendanceExportPersons(
        $personsIds: [uuid!]!
        $communionDays: [date!]!
      ) {
        persons(where: { id: { _in: $personsIds } }) {
          id
          name
          gender
          studyYearId
          kodasHistory(where: { dayId: { _in: $communionDays } }) {
            dayId
          }
        }
      }
    `,
    variables: { personsIds, communionDays },
    operationName: "attendanceExportPersons",
    asUser: uid,
    asRole: "user",
  });

  return dataOrThrow(response).persons;
}

async function fetchServantAccounts(
  uid: string,
  servantsIds: string[],
  serviceId: string | null,
): Promise<ServantAccountRow[]> {
  if (servantsIds.length === 0) return [];

  const hasNoService = serviceId === null;
  const personIdByAccountUid = await fetchPersonIdsByAccountUidAsAdmin(
    servantsIds,
  );
  const response = await makeGraphqlRequest({
    query: `
      query attendanceExportServantAccounts(
        $uids: [uuid!]!
        $servicesIds: [uuid!]!
      ) {
        authUsersData(where: { uid: { _in: $uids } }) {
          uid
          name
          adminOn(where: { adminOnService: { _in: $servicesIds } }) {
            serviceStudyYear
            serviceGender
          }
        }
      }
    `,
    variables: {
      uids: [...personIdByAccountUid.keys()],
      servicesIds: hasNoService ? [] : [serviceId],
    },
    operationName: "attendanceExportServantAccounts",
    asUser: uid,
    asRole: "user",
  });
  const accounts: (Omit<ServantAccountRow, "personId"> & { uid: string })[] =
    dataOrThrow(response).authUsersData;

  return accounts.map(({ uid, ...account }) => ({
    ...account,
    personId: personIdByAccountUid.get(uid)!,
  }));
}

/** The roster shows a servant the caller cannot open as a person, so only an admin can tell which account is his. */
async function fetchPersonIdsByAccountUidAsAdmin(
  servantsIds: string[],
): Promise<Map<string, string>> {
  const response = await makeGraphqlRequest({
    query: `
      query attendanceExportServantAccountLinks($servantsIds: [uuid!]!) {
        persons(
          where: {
            id: { _in: $servantsIds }
            uid: { _isNull: false }
            deletedAt: { _isNull: true }
          }
        ) {
          id
          uid
        }
      }
    `,
    variables: { servantsIds },
    operationName: "attendanceExportServantAccountLinks",
  });
  const links: { id: string; uid: string }[] = dataOrThrow(response).persons;

  return new Map(links.map(({ id, uid }) => [uid, id]));
}

function distinctPersonsIds(
  rows: Pick<RosterRow | AttendanceRow, "personId">[],
): string[] {
  return [...new Set(rows.map(({ personId }) => personId))];
}
