import assert from "node:assert/strict";
import { before, describe, it } from "node:test";
import {
  ensureStudyYearsAndPersonTypesExist,
  graphqlAs,
  makeServantOfGroup,
  seedGroup,
  seedHumanUserHolding,
  seedMeetingOfGroup,
  seedMeetingWithoutSchedule,
  seedMemberWithEmployeeCode,
  seedServantOnlyOn,
  seedService,
} from "../support/local_hasura";

const FOURTH_PRIMARY = 4;
const FIFTH_PRIMARY = 5;

interface RosterRow {
  asServant: boolean;
  servedStudyYears: number[] | null;
}

describe("the served study years on a meeting's roster", () => {
  let readerUid: string;

  before(async () => {
    await ensureStudyYearsAndPersonTypesExist();
    readerUid = await seedHumanUserHolding("readAllData");
  });

  async function rosterOf(meetingId: string): Promise<RosterRow[]> {
    const response = await graphqlAs(
      "user",
      `query ($meetingId: uuid!) {
         historyMeetingRoster(where: { meetingId: { _eq: $meetingId } }) {
           asServant servedStudyYears
         }
       }`,
      { meetingId },
      readerUid,
    );

    assert.equal(response.errors, undefined);

    return response.data!["historyMeetingRoster"] as RosterRow[];
  }

  it("are all the study years a servant serves, in one row", async () => {
    const serviceId = await seedService();
    await seedServantOnlyOn(serviceId, [
      { studyYear: FIFTH_PRIMARY },
      { studyYear: FOURTH_PRIMARY },
    ]);

    assert.deepEqual(
      await rosterOf(await seedMeetingWithoutSchedule(serviceId)),
      [{ asServant: true, servedStudyYears: [FOURTH_PRIMARY, FIFTH_PRIMARY] }],
    );
  });

  it("leave out the study years that the meeting is not held for", async () => {
    const serviceId = await seedService();
    await seedServantOnlyOn(serviceId, [
      { studyYear: FOURTH_PRIMARY },
      { studyYear: FIFTH_PRIMARY },
    ]);

    assert.deepEqual(
      await rosterOf(
        await seedMeetingWithoutSchedule(serviceId, { studyYear: FOURTH_PRIMARY }),
      ),
      [{ asServant: true, servedStudyYears: [FOURTH_PRIMARY] }],
    );
  });

  it("name a study year once for a servant of both its boys and its girls", async () => {
    const serviceId = await seedService();
    await seedServantOnlyOn(serviceId, [
      { studyYear: FOURTH_PRIMARY, isMale: true },
      { studyYear: FOURTH_PRIMARY, isMale: false },
    ]);

    assert.deepEqual(
      await rosterOf(await seedMeetingWithoutSchedule(serviceId)),
      [{ asServant: true, servedStudyYears: [FOURTH_PRIMARY] }],
    );
  });

  it("are empty for a servant of the whole service who is also assigned one of its study years", async () => {
    const serviceId = await seedService();
    await seedServantOnlyOn(serviceId, [
      {},
      { studyYear: FOURTH_PRIMARY },
    ]);

    assert.deepEqual(
      await rosterOf(await seedMeetingWithoutSchedule(serviceId)),
      [{ asServant: true, servedStudyYears: [] }],
    );
  });

  it("are empty for a servant of the meeting's group", async () => {
    const serviceId = await seedService();
    const groupId = await seedGroup(serviceId);
    const { personId } = await seedMemberWithEmployeeCode(serviceId);
    await makeServantOfGroup(groupId, personId);

    assert.deepEqual(await rosterOf(await seedMeetingOfGroup(groupId)), [
      { asServant: true, servedStudyYears: [] },
    ]);
  });

  it("are null for a person who does not serve", async () => {
    const serviceId = await seedService();
    await seedMemberWithEmployeeCode(serviceId);

    assert.deepEqual(
      await rosterOf(await seedMeetingWithoutSchedule(serviceId)),
      [{ asServant: false, servedStudyYears: null }],
    );
  });
});
