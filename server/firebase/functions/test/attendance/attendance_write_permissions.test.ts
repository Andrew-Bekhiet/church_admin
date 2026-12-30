import assert from "node:assert/strict";
import { describe, it } from "node:test";
import {
  RosterMember,
  RecordingScope,
  RosterEntry,
  attendanceTimesOf,
  seedAttendanceOfEveryone,
  seedRecorder,
  seedRoster,
} from "../support/attendance_seeds";
import { graphqlAs, runSql } from "../support/local_hasura";

const EARLIER = "2026-01-02T10:00:00.000Z";
const LATER = "2026-01-02T11:30:00.000Z";

const PERSONS: RosterMember[] = [
  "boy in year 4",
  "girl in year 4",
  "boy in year 5",
  "boy with no study year",
  "group member",
  "serving member, as a person",
];
const SERVANTS: RosterMember[] = [
  "servant of year 5",
  "servant of the group",
  "serving member, as a servant",
];

interface RecorderCase {
  recorder: string;
  scopes?: RecordingScope[];
  permissions?: string[];
  recordable: RosterMember[];
}

const RECORDER_CASES: RecorderCase[] = [
  {
    recorder: "a recorder of persons in one study year and gender",
    scopes: [{ on: "service", studyYear: 4, isMale: true, recordsPersons: true }],
    recordable: ["boy in year 4"],
  },
  {
    recorder: "a recorder of persons in one study year",
    scopes: [{ on: "service", studyYear: 4, recordsPersons: true }],
    recordable: ["boy in year 4", "girl in year 4"],
  },
  {
    recorder: "a recorder of persons of one gender",
    scopes: [{ on: "service", isMale: true, recordsPersons: true }],
    recordable: [
      "boy in year 4",
      "boy in year 5",
      "boy with no study year",
      "serving member, as a person",
    ],
  },
  {
    recorder: "a recorder of persons in the whole service",
    scopes: [{ on: "service", recordsPersons: true }],
    recordable: [
      "boy in year 4",
      "girl in year 4",
      "boy in year 5",
      "boy with no study year",
      "serving member, as a person",
    ],
  },
  {
    recorder: "a recorder of servants in another study year",
    scopes: [{ on: "service", studyYear: 4, recordsServants: true }],
    recordable: ["servant of year 5", "serving member, as a servant"],
  },
  {
    recorder: "a servant whose scope records nobody",
    scopes: [{ on: "service" }, { on: "group" }],
    recordable: [],
  },
  {
    recorder: "a recorder of persons in a group",
    scopes: [{ on: "group", recordsPersons: true }],
    recordable: ["group member"],
  },
  {
    recorder: "a recorder of servants in a group",
    scopes: [{ on: "group", recordsServants: true }],
    recordable: ["servant of the group"],
  },
  {
    recorder: "a church-wide recorder of persons",
    permissions: ["approved", "readAllData", "recordAllAttendance"],
    recordable: PERSONS,
  },
  {
    recorder: "a church-wide recorder of servants",
    permissions: ["approved", "readAllData", "recordAllServantsAttendance"],
    recordable: SERVANTS,
  },
  {
    recorder: "a servant who sees one study year and records another",
    scopes: [
      { on: "service", studyYear: 4 },
      { on: "service", studyYear: 5, recordsPersons: true },
    ],
    recordable: ["boy in year 5"],
  },
  {
    recorder: "a recorder of boys in one study year and girls in another",
    scopes: [
      { on: "service", studyYear: 4, isMale: true, recordsPersons: true },
      { on: "service", studyYear: 5, isMale: false, recordsPersons: true },
    ],
    recordable: ["boy in year 4"],
  },
  {
    recorder: "a group's recorder whose scope also names a study year and gender",
    scopes: [{ on: "group", studyYear: 5, isMale: false, recordsPersons: true }],
    recordable: ["group member"],
  },
  {
    recorder: "a servant who sees the whole service and records one gender",
    scopes: [{ on: "service" }, { on: "service", isMale: false, recordsPersons: true }],
    recordable: ["girl in year 4"],
  },
  {
    recorder: "a reader of the whole church who records one study year",
    scopes: [{ on: "service", studyYear: 5, recordsPersons: true }],
    permissions: ["approved", "readAllData"],
    recordable: ["boy in year 5"],
  },
  {
    recorder: "an unapproved recorder",
    scopes: [{ on: "service", recordsPersons: true, recordsServants: true }],
    permissions: [],
    recordable: [],
  },
];

describe("whose attendance a user may write", () => {
  for (const { recorder, scopes = [], permissions = ["approved"], recordable } of RECORDER_CASES) {
    const whom = recordable.length === 0 ? "nobody" : `only the ${recordable.join(", the ")}`;

    it(`${recorder} can mark present ${whom}`, async () => {
      const roster = await seedRoster();
      const uid = await seedRecorder(roster, scopes, permissions);

      for (const entry of Object.values(roster.entries)) await tryMarkPresent(uid, entry, EARLIER);

      assert.deepEqual(await attendanceTimesOf(roster), everyoneAt(EARLIER, recordable));
    });

    it(`${recorder} can change the attendance time of ${whom}`, async () => {
      const roster = await seedRoster();
      const uid = await seedRecorder(roster, scopes, permissions);
      const attendanceIds = await seedAttendanceOfEveryone(roster, EARLIER);

      for (const id of Object.values(attendanceIds)) await tryChangeTime(uid, id, LATER);

      assert.deepEqual(await attendanceTimesOf(roster), {
        ...everyoneAt(EARLIER, [...PERSONS, ...SERVANTS]),
        ...everyoneAt(LATER, recordable),
      });
    });

    it(`${recorder} can delete the attendance of ${whom}`, async () => {
      const roster = await seedRoster();
      const uid = await seedRecorder(roster, scopes, permissions);
      const attendanceIds = await seedAttendanceOfEveryone(roster, EARLIER);

      for (const id of Object.values(attendanceIds)) await tryDelete(uid, id);

      assert.deepEqual(
        await attendanceTimesOf(roster),
        everyoneAt(
          EARLIER,
          [...PERSONS, ...SERVANTS].filter((member) => !recordable.includes(member)),
        ),
      );
    });
  }
});

describe("which times a user may write", () => {
  const CHURCH_WIDE_RECORDER = [
    "approved", "readAllData", "recordAllAttendance", "recordAllServantsAttendance",
  ];

  for (const [minutesAhead, isAccepted] of [[6, false], [4, true]] as const) {
    const verdict = isAccepted ? "can" : "cannot";

    it(`attendance ${verdict} be marked ${minutesAhead} minutes ahead of the server`, async () => {
      const roster = await seedRoster();
      const uid = await seedRecorder(roster, [], CHURCH_WIDE_RECORDER);
      const time = await minutesAheadOfServer(minutesAhead);

      for (const entry of Object.values(roster.entries)) await tryMarkPresent(uid, entry, time);

      assert.deepEqual(
        await attendanceTimesOf(roster),
        isAccepted ? everyoneAt(time, [...PERSONS, ...SERVANTS]) : {},
      );
    });

    it(`an attendance time ${verdict} be moved ${minutesAhead} minutes ahead of the server`, async () => {
      const roster = await seedRoster();
      const uid = await seedRecorder(roster, [], CHURCH_WIDE_RECORDER);
      const attendanceIds = await seedAttendanceOfEveryone(roster, EARLIER);
      const time = await minutesAheadOfServer(minutesAhead);

      for (const id of Object.values(attendanceIds)) await tryChangeTime(uid, id, time);

      assert.deepEqual(
        await attendanceTimesOf(roster),
        everyoneAt(isAccepted ? time : EARLIER, [...PERSONS, ...SERVANTS]),
      );
    });
  }

  it("attendance already stored in the future can be corrected", async () => {
    const roster = await seedRoster();
    const uid = await seedRecorder(roster, [], CHURCH_WIDE_RECORDER);
    const attendanceIds = await seedAttendanceOfEveryone(roster, await minutesAheadOfServer(60));

    for (const id of Object.values(attendanceIds)) await tryChangeTime(uid, id, EARLIER);

    assert.deepEqual(
      await attendanceTimesOf(roster),
      everyoneAt(EARLIER, [...PERSONS, ...SERVANTS]),
    );
  });

  it("attendance already stored in the future can be deleted", async () => {
    const roster = await seedRoster();
    const uid = await seedRecorder(roster, [], CHURCH_WIDE_RECORDER);
    const attendanceIds = await seedAttendanceOfEveryone(roster, await minutesAheadOfServer(60));

    for (const id of Object.values(attendanceIds)) await tryDelete(uid, id);

    assert.deepEqual(await attendanceTimesOf(roster), {});
  });
});

function tryMarkPresent(uid: string, entry: RosterEntry, datetime: string) {
  return graphqlAs(
    "user",
    `mutation ($object: HistoryAttendanceHistoryInsertInput!) {
      insertHistoryAttendanceHistoryOne(object: $object) { id }
    }`,
    { object: { ...entry, datetime } },
    uid,
  );
}

function tryChangeTime(uid: string, attendanceId: string, datetime: string) {
  return graphqlAs(
    "user",
    `mutation ($id: uuid!, $datetime: timestamptz!) {
      updateHistoryAttendanceHistoryByPk(pkColumns: { id: $id }, _set: { datetime: $datetime }) { id }
    }`,
    { id: attendanceId, datetime },
    uid,
  );
}

function tryDelete(uid: string, attendanceId: string) {
  return graphqlAs(
    "user",
    "mutation ($id: uuid!) { deleteHistoryAttendanceHistoryByPk(id: $id) { id } }",
    { id: attendanceId },
    uid,
  );
}

function everyoneAt(time: string, members: RosterMember[]): Partial<Record<RosterMember, string>> {
  return Object.fromEntries(members.map((member) => [member, time]));
}

async function minutesAheadOfServer(minutes: number): Promise<string> {
  const [[serverMilliseconds]] = await runSql(
    "select floor(extract(epoch from now()) * 1000)::bigint",
  );

  return new Date(Number(serverMilliseconds) + minutes * 60_000).toISOString();
}
