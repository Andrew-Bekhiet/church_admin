import { randomUUID } from "node:crypto";
import assert from "node:assert/strict";
import { before, describe, it } from "node:test";
import {
  ensureStudyYearsAndPersonTypesExist,
  graphqlAs,
  recordAttendanceByHand,
  runSql,
  seedGroup,
  seedHumanUser,
  seedMeetingWithoutSchedule,
  seedMemberWithEmployeeCode,
  seedScheduledMeeting,
  seedService,
  tableRowOf,
} from "../support/local_hasura";

type Audience = "onlyPersons" | "onlyServants" | "personsAndServants";

interface Assignment {
  toService?: string;
  toGroup?: string;
  studyYear?: number;
  gender?: boolean;
  recordsPersons?: boolean;
  recordsServants?: boolean;
}

interface MeetingInput {
  audience?: Audience;
  serviceStudyYear?: number;
  serviceGender?: boolean;
  autoAttendanceWeekday?: number | null;
  autoAttendanceStartTime?: string | null;
  autoAttendanceEndTime?: string | null;
  autoCommunionStartTime?: string | null;
  autoCommunionEndTime?: string | null;
  autoAttendanceRecordsServants?: boolean;
}

const FRIDAY_MORNING: MeetingInput = {
  autoAttendanceWeekday: 5,
  autoAttendanceStartTime: "09:00:00",
  autoAttendanceEndTime: "11:00:00",
};
const EARLY_COMMUNION: MeetingInput = {
  autoCommunionStartTime: "07:00:00",
  autoCommunionEndTime: "08:00:00",
};
const NO_COMMUNION: MeetingInput = {
  autoCommunionStartTime: null,
  autoCommunionEndTime: null,
};
const NO_SCHEDULE: MeetingInput = {
  autoAttendanceWeekday: null,
  autoAttendanceStartTime: null,
  autoAttendanceEndTime: null,
  ...NO_COMMUNION,
};

async function seedAssignedUser(assignment: Assignment): Promise<string> {
  const uid = await seedHumanUser();
  const target = assignment.toService ? "service" : "group";
  const targetId = assignment.toService ?? assignment.toGroup;
  const scopeColumns = target === "service" ? ", service_study_year, service_gender" : "";
  const scopeValues = target === "service"
    ? `, ${assignment.studyYear ?? "null"}, ${assignment.gender ?? "null"}`
    : "";

  await runSql(
    `insert into auth.users_admin_on
       (uid, admin_on_${target}, ${target}_allow_record_attendance,
        ${target}_allow_record_servants_attendance${scopeColumns})
     values ('${uid}', '${targetId}', ${assignment.recordsPersons ?? "null"},
       ${assignment.recordsServants ?? "null"}${scopeValues});`,
  );

  return uid;
}

async function grant(uid: string, ...permissions: string[]): Promise<void> {
  await runSql(
    `insert into auth.permissions (name)
     values ${permissions.map((permission) => `('${permission}')`).join(", ")}
     on conflict do nothing;
     insert into auth.users_permissions (uid, permission)
     values ${permissions.map((permission) => `('${uid}', '${permission}')`).join(", ")};`,
  );
}

async function seedUserHolding(...permissions: string[]): Promise<string> {
  const uid = await seedHumanUser();
  await grant(uid, ...permissions);

  return uid;
}

async function seedMeetingFor(audience: Audience, serviceId: string): Promise<string> {
  const meetingId = await seedMeetingWithoutSchedule(serviceId);
  await runSql(
    `update history.meetings set audience = '${audience}' where id = '${meetingId}';`,
  );

  return meetingId;
}

async function saveAs(
  uid: string,
  meetingId: string,
  changes: MeetingInput & { name?: string; isArchived?: boolean },
): Promise<boolean> {
  const response = await graphqlAs(
    "user",
    `mutation ($id: uuid!, $changes: HistoryMeetingsSetInput!) {
      updateHistoryMeetings(where: { id: { _eq: $id } }, _set: $changes) { affectedRows }
    }`,
    { id: meetingId, changes },
    uid,
  );

  return affectedOneRow(response.data?.updateHistoryMeetings);
}

function affectedOneRow(mutationResult: unknown): boolean {
  return (mutationResult as { affectedRows: number } | undefined)?.affectedRows === 1;
}

async function createAs(
  uid: string,
  owner: { serviceId: string } | { groupId: string },
  meeting: MeetingInput = {},
): Promise<boolean> {
  const response = await graphqlAs(
    "user",
    `mutation ($meeting: HistoryMeetingsInsertInput!) {
      insertHistoryMeetings(objects: [$meeting]) { affectedRows }
    }`,
    { meeting: { name: "new meeting", ...owner, ...meeting } },
    uid,
  );

  return affectedOneRow(response.data?.insertHistoryMeetings);
}

async function deleteAs(uid: string, meetingId: string): Promise<boolean> {
  const response = await graphqlAs(
    "user",
    `mutation ($id: uuid!) {
      deleteHistoryMeetings(where: { id: { _eq: $id } }) { affectedRows }
    }`,
    { id: meetingId },
    uid,
  );

  return affectedOneRow(response.data?.deleteHistoryMeetings);
}

describe("who may edit a meeting", () => {
  before(ensureStudyYearsAndPersonTypesExist);

  it("an assignment to the service without any record flag is not enough", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingFor("personsAndServants", serviceId);
    const uid = await seedAssignedUser({ toService: serviceId });

    assert.equal(await saveAs(uid, meetingId, { name: "renamed" }), false);
  });

  for (const [flag, audience, isAllowed] of [
    ["recordsPersons", "onlyPersons", true],
    ["recordsPersons", "personsAndServants", true],
    ["recordsPersons", "onlyServants", false],
    ["recordsServants", "onlyPersons", false],
    ["recordsServants", "personsAndServants", true],
    ["recordsServants", "onlyServants", true],
  ] as const) {
    it(`an assignment that ${flag} ${isAllowed ? "may" : "may not"} edit a meeting for ${audience}`, async () => {
      const serviceId = await seedService();
      const meetingId = await seedMeetingFor(audience, serviceId);
      const uid = await seedAssignedUser({ toService: serviceId, [flag]: true });

      assert.equal(await saveAs(uid, meetingId, { name: "renamed" }), isAllowed);
    });
  }

  for (const [permission, audience, isAllowed] of [
    ["recordAllAttendance", "onlyPersons", true],
    ["recordAllAttendance", "onlyServants", false],
    ["recordAllServantsAttendance", "onlyServants", true],
    ["recordAllServantsAttendance", "onlyPersons", false],
  ] as const) {
    it(`a user holding ${permission} ${isAllowed ? "may" : "may not"} edit a meeting for ${audience}`, async () => {
      const meetingId = await seedMeetingFor(audience, await seedService());
      const uid = await seedUserHolding("readAllData", permission);

      assert.equal(await saveAs(uid, meetingId, { name: "renamed" }), isAllowed);
    });
  }

  it("a church-wide recording permission without readAllData edits and schedules nothing, as it records nothing", async () => {
    const meetingId = await seedMeetingFor("personsAndServants", await seedService());
    const uid = await seedUserHolding("recordAllAttendance", "recordAllServantsAttendance");

    assert.equal(await saveAs(uid, meetingId, { name: "renamed" }), false);
    assert.equal(await saveAs(uid, meetingId, FRIDAY_MORNING), false);
  });

  it("an unapproved user may not, whatever their assignment records", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingFor("personsAndServants", serviceId);
    const uid = await seedAssignedUser({
      toService: serviceId,
      recordsPersons: true,
      recordsServants: true,
    });
    await runSql(`delete from auth.users_permissions where uid = '${uid}';`);

    assert.equal(await saveAs(uid, meetingId, { name: "renamed" }), false);
  });

  it("a recorder of another service may not", async () => {
    const meetingId = await seedMeetingFor("personsAndServants", await seedService());
    const uid = await seedAssignedUser({
      toService: await seedService(),
      recordsPersons: true,
      recordsServants: true,
    });

    assert.equal(await saveAs(uid, meetingId, { name: "renamed" }), false);
  });

  it("a recorder of one study year may edit that year's meeting but not the whole service's", async () => {
    const serviceId = await seedService();
    const wholeServiceMeeting = await seedMeetingFor("onlyPersons", serviceId);
    const fourthYearMeeting = await seedMeetingFor("onlyPersons", serviceId);
    await runSql(
      `update history.meetings set service_study_year = 4 where id = '${fourthYearMeeting}';`,
    );
    const uid = await seedAssignedUser({
      toService: serviceId,
      studyYear: 4,
      recordsPersons: true,
    });

    assert.equal(await saveAs(uid, fourthYearMeeting, { name: "renamed" }), true);
    assert.equal(await saveAs(uid, wholeServiceMeeting, { name: "renamed" }), false);
  });

  it("a recorder of the group may edit the group's meeting, another of its servants may not", async () => {
    const groupId = await seedGroup(await seedService());
    const meetingId = randomUUID();
    await runSql(
      `insert into history.meetings (id, name, group_id)
       values ('${meetingId}', 'meeting', '${groupId}');`,
    );
    const recorder = await seedAssignedUser({ toGroup: groupId, recordsPersons: true });
    const servant = await seedAssignedUser({ toGroup: groupId });

    assert.equal(await saveAs(recorder, meetingId, { name: "renamed" }), true);
    assert.equal(await saveAs(servant, meetingId, { name: "renamed" }), false);
  });

  it("a recorder may archive the default meeting, which leaves the service without one", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingFor("onlyPersons", serviceId);
    await runSql(
      `update public.services set default_meeting_id = '${meetingId}' where id = '${serviceId}';`,
    );
    const uid = await seedAssignedUser({ toService: serviceId, recordsPersons: true });

    assert.equal(await saveAs(uid, meetingId, { isArchived: true }), true);
    assert.equal(
      (await tableRowOf("public.services", serviceId)).default_meeting_id,
      null,
    );
  });
});

describe("changing who a meeting is for", () => {
  for (const [flag, others, to] of [
    ["recordsPersons", "servants", "onlyPersons"],
    ["recordsServants", "persons", "onlyServants"],
  ] as const) {
    it(`an assignment that only ${flag} may not take the ${others} out of a meeting for everyone`, async () => {
      const serviceId = await seedService();
      const meetingId = await seedMeetingFor("personsAndServants", serviceId);
      const uid = await seedAssignedUser({ toService: serviceId, [flag]: true });

      assert.equal(await saveAs(uid, meetingId, { audience: to }), false);
      assert.equal(await saveAs(uid, meetingId, { audience: "personsAndServants" }), true);
    });
  }

  for (const [flag, to] of [
    ["recordsPersons", "onlyServants"],
    ["recordsServants", "onlyPersons"],
  ] as const) {
    it(`an assignment that only ${flag} may not hand a meeting for everyone over to ${to}`, async () => {
      const serviceId = await seedService();
      const meetingId = await seedMeetingFor("personsAndServants", serviceId);
      const uid = await seedAssignedUser({ toService: serviceId, [flag]: true });

      assert.equal(await saveAs(uid, meetingId, { audience: to }), false);
    });
  }

  for (const [flag, others, from] of [
    ["recordsPersons", "servants", "onlyPersons"],
    ["recordsServants", "persons", "onlyServants"],
  ] as const) {
    it(`an assignment that only ${flag} may not open a meeting for ${from} to the ${others} as well`, async () => {
      const serviceId = await seedService();
      const meetingId = await seedMeetingFor(from, serviceId);
      const uid = await seedAssignedUser({ toService: serviceId, [flag]: true });

      assert.equal(await saveAs(uid, meetingId, { audience: "personsAndServants" }), false);
      assert.equal(await saveAs(uid, meetingId, { audience: from }), true);
    });
  }

  it("a recorder of both may change a meeting to any audience", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingFor("personsAndServants", serviceId);
    const uid = await seedAssignedUser({
      toService: serviceId,
      recordsPersons: true,
      recordsServants: true,
    });

    for (const audience of ["onlyPersons", "onlyServants", "personsAndServants"] as const) {
      assert.equal(await saveAs(uid, meetingId, { audience }), true);
    }
  });
});

describe("turning on automatic attendance", () => {
  it("a recorder of persons may set the schedule", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingFor("personsAndServants", serviceId);
    const uid = await seedAssignedUser({ toService: serviceId, recordsPersons: true });

    assert.equal(await saveAs(uid, meetingId, FRIDAY_MORNING), true);
  });

  it("a recorder of servants may not set a schedule that also records persons", async () => {
    const serviceId = await seedService();
    const mixedMeeting = await seedMeetingFor("personsAndServants", serviceId);
    const servantsMeeting = await seedMeetingFor("onlyServants", serviceId);
    const uid = await seedAssignedUser({ toService: serviceId, recordsServants: true });

    assert.equal(await saveAs(uid, mixedMeeting, FRIDAY_MORNING), false);
    assert.equal(await saveAs(uid, servantsMeeting, FRIDAY_MORNING), true);
  });

  it("only a recorder of servants may make fingerprints record servants", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingFor("personsAndServants", serviceId);
    const recordsPersons = await seedAssignedUser({ toService: serviceId, recordsPersons: true });
    const recordsBoth = await seedAssignedUser({
      toService: serviceId,
      recordsPersons: true,
      recordsServants: true,
    });
    const alsoServants = { ...FRIDAY_MORNING, autoAttendanceRecordsServants: true };

    assert.equal(await saveAs(recordsPersons, meetingId, alsoServants), false);
    assert.equal(await saveAs(recordsBoth, meetingId, alsoServants), true);
  });

  for (const [flag, others] of [
    ["recordsPersons", "servants"],
    ["recordsServants", "persons"],
  ] as const) {
    describe(`an assignment that only ${flag}, on a meeting whose fingerprints also record ${others}`, () => {
      async function seedScheduleForEveryone(): Promise<{ meetingId: string; uid: string }> {
        const { meetingId, serviceId } = await seedScheduledMeeting({
          isoWeekday: 5,
          attendance: ["09:00", "11:00"],
          communion: ["07:00", "08:00"],
          recordsServants: true,
        });

        return {
          meetingId,
          uid: await seedAssignedUser({ toService: serviceId, [flag]: true }),
        };
      }

      it("may rename it", async () => {
        const { meetingId, uid } = await seedScheduleForEveryone();

        assert.equal(await saveAs(uid, meetingId, { name: "renamed" }), true);
      });

      for (const [change, input] of [
        ["the weekday", { autoAttendanceWeekday: 1 }],
        ["the start of the attendance window", { autoAttendanceStartTime: "09:30:00" }],
        ["the end of the attendance window", { autoAttendanceEndTime: "23:00:00" }],
        ["the start of the communion window", { autoCommunionStartTime: "01:00:00" }],
        ["the end of the communion window", { autoCommunionEndTime: "08:30:00" }],
      ] as const) {
        it(`may not change ${change}`, async () => {
          const { meetingId, uid } = await seedScheduleForEveryone();

          assert.equal(await saveAs(uid, meetingId, input), false);
        });
      }

      for (const [part, input] of [
        ["the schedule", NO_SCHEDULE],
        ["the communion window", NO_COMMUNION],
      ] as const) {
        it(`may not turn ${part} off`, async () => {
          const { meetingId, uid } = await seedScheduleForEveryone();

          assert.equal(await saveAs(uid, meetingId, input), false);
        });
      }

      it("may archive it", async () => {
        const { meetingId, uid } = await seedScheduleForEveryone();

        assert.equal(await saveAs(uid, meetingId, { isArchived: true }), true);
      });
    });
  }

  it("a recorder of persons may set a communion window only where no servant attends", async () => {
    const serviceId = await seedService();
    const mixedMeeting = await seedMeetingFor("personsAndServants", serviceId);
    const personsMeeting = await seedMeetingFor("onlyPersons", serviceId);
    const uid = await seedAssignedUser({ toService: serviceId, recordsPersons: true });
    const withCommunion = { ...FRIDAY_MORNING, ...EARLY_COMMUNION };

    assert.equal(await saveAs(uid, mixedMeeting, withCommunion), false);
    assert.equal(await saveAs(uid, personsMeeting, withCommunion), true);
  });

  it("a recorder of both may set a communion window where both attend", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingFor("personsAndServants", serviceId);
    const uid = await seedAssignedUser({
      toService: serviceId,
      recordsPersons: true,
      recordsServants: true,
    });

    assert.equal(
      await saveAs(uid, meetingId, { ...FRIDAY_MORNING, ...EARLY_COMMUNION }),
      true,
    );
  });

  for (const [flag, others] of [
    ["recordsPersons", "servants"],
    ["recordsServants", "persons"],
  ] as const) {
    it(`an assignment that only ${flag} may not add a communion window to a schedule that also records ${others}`, async () => {
      const { meetingId, serviceId } = await seedScheduledMeeting({
        isoWeekday: 5,
        attendance: ["09:00", "11:00"],
        recordsServants: true,
      });
      const uid = await seedAssignedUser({ toService: serviceId, [flag]: true });

      assert.equal(await saveAs(uid, meetingId, EARLY_COMMUNION), false);
    });
  }

  it("a recorder of persons may not open a meeting with a communion window to servants", async () => {
    const { meetingId, serviceId } = await seedScheduledMeeting({
      isoWeekday: 5,
      attendance: ["09:00", "11:00"],
      communion: ["07:00", "08:00"],
    });
    await runSql(
      `update history.meetings set audience = 'onlyPersons' where id = '${meetingId}';`,
    );
    const uid = await seedAssignedUser({ toService: serviceId, recordsPersons: true });

    assert.equal(await saveAs(uid, meetingId, { audience: "personsAndServants" }), false);
  });

  it("a recorder of persons may not set the schedule of a meeting whose servants toggle was left on", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingFor("personsAndServants", serviceId);
    await runSql(
      `update history.meetings set auto_attendance_records_servants = true where id = '${meetingId}';`,
    );
    const uid = await seedAssignedUser({ toService: serviceId, recordsPersons: true });

    assert.equal(await saveAs(uid, meetingId, FRIDAY_MORNING), false);
  });

  for (const [flag, from] of [
    ["recordsPersons", "onlyPersons"],
    ["recordsServants", "onlyServants"],
  ] as const) {
    it(`an assignment that only ${flag} may not open a scheduled meeting for ${from} to everyone`, async () => {
      const { meetingId, serviceId } = await seedScheduledMeeting({
        isoWeekday: 5,
        attendance: ["09:00", "11:00"],
        recordsServants: true,
      });
      await runSql(
        `update history.meetings set audience = '${from}' where id = '${meetingId}';`,
      );
      const uid = await seedAssignedUser({ toService: serviceId, [flag]: true });

      assert.equal(await saveAs(uid, meetingId, { audience: "personsAndServants" }), false);
      assert.equal(await saveAs(uid, meetingId, { name: "renamed" }), true);
    });
  }
});

describe("turning off automatic attendance", () => {
  const NO_SERVANTS: MeetingInput = { autoAttendanceRecordsServants: false };

  async function mayAssignmentSave(
    assignment: Assignment,
    { audience = "personsAndServants", ...schedule }: {
      audience?: Audience;
      communion?: [string, string];
      recordsServants?: boolean;
    },
    changes: MeetingInput,
  ): Promise<boolean> {
    const { meetingId, serviceId } = await seedScheduledMeeting({
      isoWeekday: 5,
      attendance: ["09:00", "11:00"],
      ...schedule,
    });
    await runSql(
      `update history.meetings set audience = '${audience}' where id = '${meetingId}';`,
    );
    const uid = await seedAssignedUser({ toService: serviceId, ...assignment });

    return saveAs(uid, meetingId, changes);
  }

  const communion: [string, string] = ["07:00", "08:00"];

  for (const [flag, isAllowed] of [
    ["recordsPersons", false],
    ["recordsServants", true],
  ] as const) {
    it(`an assignment that only ${flag} ${isAllowed ? "may" : "may not"} stop fingerprints recording servants`, async () => {
      assert.equal(
        await mayAssignmentSave({ [flag]: true }, { recordsServants: true }, NO_SERVANTS),
        isAllowed,
      );
    });

    it(`an assignment that only ${flag} ${isAllowed ? "may not" : "may"} turn off a schedule that records persons alone`, async () => {
      assert.equal(await mayAssignmentSave({ [flag]: true }, {}, NO_SCHEDULE), !isAllowed);
    });

    it(`an assignment that only ${flag} may not turn off a schedule whose communion window alone records everyone`, async () => {
      for (const changes of [NO_SCHEDULE, NO_COMMUNION]) {
        assert.equal(await mayAssignmentSave({ [flag]: true }, { communion }, changes), false);
      }
    });
  }

  for (const [flag, audience] of [
    ["recordsPersons", "onlyPersons"],
    ["recordsServants", "onlyServants"],
  ] as const) {
    it(`an assignment that only ${flag} may turn off any part of a schedule for ${audience}`, async () => {
      for (const changes of [NO_COMMUNION, NO_SERVANTS, NO_SCHEDULE]) {
        assert.equal(
          await mayAssignmentSave(
            { [flag]: true },
            { audience, communion, recordsServants: true },
            changes,
          ),
          true,
        );
      }
    });
  }

  it("a recorder of both may turn off any part of a schedule for everyone", async () => {
    for (const changes of [NO_COMMUNION, NO_SERVANTS, NO_SCHEDULE]) {
      assert.equal(
        await mayAssignmentSave(
          { recordsPersons: true, recordsServants: true },
          { communion, recordsServants: true },
          changes,
        ),
        true,
      );
    }
  });

  it("a servants toggle left on without a schedule stops nobody from switching it off", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingFor("personsAndServants", serviceId);
    await runSql(
      `update history.meetings set auto_attendance_records_servants = true where id = '${meetingId}';`,
    );
    const uid = await seedAssignedUser({ toService: serviceId, recordsPersons: true });

    assert.equal(await saveAs(uid, meetingId, NO_SERVANTS), true);
  });
});

describe("who may create a meeting", () => {
  before(ensureStudyYearsAndPersonTypesExist);

  it("a recorder of the service may, one of its other servants may not", async () => {
    const serviceId = await seedService();
    const recorder = await seedAssignedUser({ toService: serviceId, recordsPersons: true });
    const servant = await seedAssignedUser({ toService: serviceId });

    assert.equal(await createAs(recorder, { serviceId }), true);
    assert.equal(await createAs(servant, { serviceId }), false);
  });

  it("a recorder may not create a meeting for people they do not record", async () => {
    const serviceId = await seedService();
    const uid = await seedAssignedUser({ toService: serviceId, recordsPersons: true });

    assert.equal(await createAs(uid, { serviceId }, { audience: "onlyServants" }), false);
    for (const recordingServants of [
      { autoAttendanceRecordsServants: true },
      EARLY_COMMUNION,
    ]) {
      assert.equal(
        await createAs(uid, { serviceId }, { ...FRIDAY_MORNING, ...recordingServants }),
        false,
      );
    }
  });

  it("a recorder of one gender may not create a meeting for everyone in the service", async () => {
    const serviceId = await seedService();
    const uid = await seedAssignedUser({
      toService: serviceId,
      gender: true,
      recordsPersons: true,
    });

    assert.equal(await createAs(uid, { serviceId }), false);
    assert.equal(await createAs(uid, { serviceId }, { serviceGender: true }), true);
  });

  for (const recordAllPermission of ["recordAllAttendance", "recordAllServantsAttendance"]) {
    it(`a church-wide editor holding ${recordAllPermission} gives a new service and a new group their default meetings`, async () => {
      const uid = await seedUserHolding("readAllData", "writeAllData", recordAllPermission);
      const created = await graphqlAs(
        "user",
        `mutation ($service: String!) { insertServicesOne(object: { name: $service }) { id } }`,
        { service: `service ${randomUUID()}` },
        uid,
      );
      const { id: serviceId } = created.data!.insertServicesOne as { id: string };
      const withGroup = await graphqlAs(
        "user",
        `mutation ($serviceId: uuid!) {
          insertGroupsOne(object: { name: "group", serviceId: $serviceId }) { id }
        }`,
        { serviceId },
        uid,
      );
      const { id: groupId } = withGroup.data!.insertGroupsOne as { id: string };

      const withMeetings = await graphqlAs(
        "user",
        `mutation ($serviceId: uuid!, $groupId: uuid!) {
          ofService: insertHistoryMeetingsOne(object: { name: "service's", serviceId: $serviceId }) { id }
          ofGroup: insertHistoryMeetingsOne(object: { name: "group's", groupId: $groupId }) { id }
        }`,
        { serviceId, groupId },
        uid,
      );
      const { ofService, ofGroup } = withMeetings.data as Record<string, { id: string }>;
      await graphqlAs(
        "user",
        `mutation ($serviceId: uuid!, $groupId: uuid!, $ofService: uuid!, $ofGroup: uuid!) {
          updateServicesByPk(pkColumns: { id: $serviceId }, _set: { defaultMeetingId: $ofService }) { id }
          updateGroupsByPk(pkColumns: { id: $groupId }, _set: { defaultMeetingId: $ofGroup }) { id }
        }`,
        { serviceId, groupId, ofService: ofService.id, ofGroup: ofGroup.id },
        uid,
      );

      assert.equal(
        (await tableRowOf("public.services", serviceId)).default_meeting_id,
        ofService.id,
      );
      assert.equal(
        (await tableRowOf("public.groups", groupId)).default_meeting_id,
        ofGroup.id,
      );
    });
  }
});

describe("who may delete a meeting", () => {
  it("a recorder who may delete data, and not one who may only edit it", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingFor("onlyPersons", serviceId);
    const editor = await seedAssignedUser({ toService: serviceId, recordsPersons: true });
    const deleter = await seedAssignedUser({ toService: serviceId, recordsPersons: true });
    await grant(deleter, "deleteData");

    assert.equal(await deleteAs(editor, meetingId), false);
    assert.equal(await deleteAs(deleter, meetingId), true);
  });

  it("nobody, once attendance was recorded in it", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingFor("onlyPersons", serviceId);
    const uid = await seedAssignedUser({ toService: serviceId, recordsPersons: true });
    await grant(uid, "deleteData");
    const { personId } = await seedMemberWithEmployeeCode(serviceId);
    await recordAttendanceByHand({
      meetingId,
      personId,
      at: "2026-01-02T10:00:00Z",
      recordedBy: uid,
    });

    assert.equal(await deleteAs(uid, meetingId), false);
    assert.equal((await tableRowOf("history.meetings", meetingId)).id, meetingId);
  });
});
