import assert from "node:assert/strict";
import { before, describe, it } from "node:test";
import {
  ensureStudyYearsAndPersonTypesExist,
  makeServantOf,
  recordAttendanceByHand,
  removeEveryScopeOf,
  runSql,
  seedHumanUser,
  seedMeetingWithoutSchedule,
  seedMemberWithEmployeeCode,
  seedServantOnlyOn,
  seedService,
} from "../support/local_hasura";

const FOURTH_PRIMARY = 4;
const FIFTH_PRIMARY = 5;

interface MeetingDayRow {
  persons: number;
  servants: number;
  servedStudyYears: number[] | null;
  ofServedMales: number[] | null;
  ofServedFemales: number[] | null;
}

async function daysOf(meetingId: string): Promise<MeetingDayRow[]> {
  const rows = await runSql(
    `select json_build_object(
       'persons', persons_count,
       'servants', servants_count,
       'servedStudyYears', served_study_years,
       'ofServedMales', study_years_of_served_males,
       'ofServedFemales', study_years_of_served_females
     )::text
     from history.meeting_days where meeting_id = '${meetingId}';`,
  );

  return rows.map(([row]) => JSON.parse(row));
}

describe("the servants counted on a day of a meeting", () => {
  let recorderUid: string;

  before(async () => {
    await ensureStudyYearsAndPersonTypesExist();
    recorderUid = await seedHumanUser();
  });

  async function recordAttendance(
    meetingId: string,
    personId: string,
    { asServant }: { asServant: boolean },
  ): Promise<void> {
    await recordAttendanceByHand({
      meetingId,
      personId,
      asServant,
      at: "2026-07-12T09:00:00Z",
      recordedBy: recorderUid,
    });
  }

  it("count once under all the study years they serve", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingWithoutSchedule(serviceId);
    const servant = await seedServantOnlyOn(serviceId, [
      { studyYear: FOURTH_PRIMARY },
      { studyYear: FIFTH_PRIMARY },
    ]);
    await recordAttendance(meetingId, servant.personId, { asServant: true });

    assert.deepEqual(await daysOf(meetingId), [{
      persons: 0,
      servants: 1,
      servedStudyYears: [FOURTH_PRIMARY, FIFTH_PRIMARY],
      ofServedMales: [FOURTH_PRIMARY, FIFTH_PRIMARY],
      ofServedFemales: [FOURTH_PRIMARY, FIFTH_PRIMARY],
    }]);
  });

  it("count under no study year when they serve the whole service", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingWithoutSchedule(serviceId);
    const servant = await seedServantOnlyOn(serviceId, [
      {},
      { studyYear: FOURTH_PRIMARY },
    ]);
    await recordAttendance(meetingId, servant.personId, { asServant: true });

    assert.deepEqual(await daysOf(meetingId), [{
      persons: 0,
      servants: 1,
      servedStudyYears: [],
      ofServedMales: [],
      ofServedFemales: [],
    }]);
  });

  it("still count, under no study year, after they stop serving", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingWithoutSchedule(serviceId);
    const { personId } = await seedMemberWithEmployeeCode(await seedService());
    const servantUid = await makeServantOf(serviceId, personId, [
      { studyYear: FOURTH_PRIMARY },
    ]);
    await recordAttendance(meetingId, personId, { asServant: true });
    await removeEveryScopeOf(servantUid);

    assert.deepEqual(await daysOf(meetingId), [{
      persons: 0,
      servants: 1,
      servedStudyYears: [],
      ofServedMales: [],
      ofServedFemales: [],
    }]);
  });

  it("leave out a servant who attended as a member", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingWithoutSchedule(serviceId);
    const { personId } = await seedMemberWithEmployeeCode(serviceId);
    await makeServantOf(serviceId, personId, [{ studyYear: FOURTH_PRIMARY }]);
    await recordAttendance(meetingId, personId, { asServant: false });

    assert.deepEqual(await daysOf(meetingId), [{
      persons: 1,
      servants: 0,
      servedStudyYears: null,
      ofServedMales: null,
      ofServedFemales: null,
    }]);
  });

  it("serve a study year only for the gender their scope names", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingWithoutSchedule(serviceId);
    const servant = await seedServantOnlyOn(serviceId, [
      { studyYear: FOURTH_PRIMARY, isMale: true },
      { studyYear: FIFTH_PRIMARY, isMale: false },
    ]);
    await recordAttendance(meetingId, servant.personId, { asServant: true });

    assert.deepEqual(await daysOf(meetingId), [{
      persons: 0,
      servants: 1,
      servedStudyYears: [FOURTH_PRIMARY, FIFTH_PRIMARY],
      ofServedMales: [FOURTH_PRIMARY],
      ofServedFemales: [FIFTH_PRIMARY],
    }]);
  });

  it("serve no boys at a meeting held for girls", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingWithoutSchedule(serviceId, {
      isMale: false,
    });
    const servant = await seedServantOnlyOn(serviceId, [
      { studyYear: FOURTH_PRIMARY },
    ]);
    await recordAttendance(meetingId, servant.personId, { asServant: true });

    assert.deepEqual(await daysOf(meetingId), [{
      persons: 0,
      servants: 1,
      servedStudyYears: [FOURTH_PRIMARY],
      ofServedMales: [],
      ofServedFemales: [FOURTH_PRIMARY],
    }]);
  });

  it("serve no girls at a meeting held for boys", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingWithoutSchedule(serviceId, {
      isMale: true,
    });
    const servant = await seedServantOnlyOn(serviceId, [
      { studyYear: FOURTH_PRIMARY },
    ]);
    await recordAttendance(meetingId, servant.personId, { asServant: true });

    assert.deepEqual(await daysOf(meetingId), [{
      persons: 0,
      servants: 1,
      servedStudyYears: [FOURTH_PRIMARY],
      ofServedMales: [FOURTH_PRIMARY],
      ofServedFemales: [],
    }]);
  });
});
