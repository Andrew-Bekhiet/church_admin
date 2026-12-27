import assert from "node:assert/strict";
import { before, describe, it } from "node:test";
import {
  grantPermissions,
  seedChurchWideExporter,
  seedExporterOf,
  seedMeetingOf,
  seedPersonInGroup,
  seedPersonInService,
  seedServant,
} from "../support/attendance_export_seeds";
import {
  exportAs,
  openExportAs,
  PERSONS_SHEET,
  readDisplayedRow,
  readDisplayedRows,
  readNames,
  SERVANTS_SHEET,
  SUMMARY_SHEET,
} from "../support/attendance_export_workbook";
import { recordSacramentDay, seedServantAssignment } from "../support/khen_etfi_seeds";
import {
  ensureStudyYearsAndPersonTypesExist,
  recordAttendanceByHand,
  seedGroup,
  seedHumanUser,
  seedService,
} from "../support/local_hasura";

const FRIDAY_EVENING = "2026-10-02T15:05:00Z";

async function seedMeetingWithTwoStudyYears() {
  const serviceId = await seedService();
  const meetingId = await seedMeetingOf({ serviceId });
  const [fourthYearPersonId, fifthYearPersonId] = [
    await seedPersonInService(serviceId, { name: "مينا عادل", studyYear: 4 }),
    await seedPersonInService(serviceId, { name: "مريم سمير", studyYear: 5 }),
  ];
  const recordedBy = await seedHumanUser();
  for (const personId of [fourthYearPersonId, fifthYearPersonId]) {
    await recordAttendanceByHand({ meetingId, personId, at: FRIDAY_EVENING, recordedBy });
  }

  return { serviceId, meetingId, recordedBy };
}

function assertPermissionDenied(uid: string, meetingId: string) {
  return assert.rejects(exportAs(uid, { meetingId }), { code: "permission-denied" });
}

describe("who may export the attendance of a meeting", () => {
  before(ensureStudyYearsAndPersonTypesExist);

  it("refuses a servant who sees the meeting but holds no export permission on its service", async () => {
    const { serviceId, meetingId } = await seedMeetingWithTwoStudyYears();
    const uid = await seedHumanUser();
    await seedServantAssignment(uid, { serviceId }, { allowEdit: true, allowExport: true });

    await assertPermissionDenied(uid, meetingId);
  });

  it("refuses a servant who sees the whole church but may not export it", async () => {
    const { meetingId } = await seedMeetingWithTwoStudyYears();
    const uid = await seedHumanUser();
    await grantPermissions(uid, "readAllData");

    await assertPermissionDenied(uid, meetingId);
  });

  it("refuses a servant who may export the whole church's data but not its attendance", async () => {
    const { meetingId } = await seedMeetingWithTwoStudyYears();
    const uid = await seedHumanUser();
    await grantPermissions(uid, "readAllData", "exportAllData");

    await assertPermissionDenied(uid, meetingId);
  });

  it("refuses a servant who may export every meeting's attendance a meeting he cannot see", async () => {
    const { meetingId } = await seedMeetingWithTwoStudyYears();
    const uid = await seedHumanUser();
    await grantPermissions(uid, "exportAllAttendance");

    await assertPermissionDenied(uid, meetingId);
  });

  it("gives a servant who may export every meeting's attendance only the people he can see", async () => {
    const { serviceId, meetingId } = await seedMeetingWithTwoStudyYears();
    const uid = await seedHumanUser();
    await grantPermissions(uid, "exportAllAttendance");
    await seedServantAssignment(uid, { serviceId, serviceStudyYear: 4 });

    const workbook = await openExportAs(uid, { meetingId });

    assert.deepEqual(readNames(workbook, PERSONS_SHEET), ["مينا عادل"]);
    assert.match(readDisplayedRow(workbook, SUMMARY_SHEET, "سجلات حضور غير مدرجة")[1], /^1 /);
  });

  it("gives an exporter of one study year every servant of the meeting", async () => {
    const { serviceId, meetingId } = await seedMeetingWithTwoStudyYears();
    const servants = [
      await seedServant("أبانوب", { serviceId, serviceStudyYear: 4 }),
      await seedServant("كيرلس", { serviceId, serviceStudyYear: 5 }),
    ];
    const uid = await seedExporterOf({ serviceId, serviceStudyYear: 5 });

    const workbook = await openExportAs(uid, { meetingId });

    assert.deepEqual(
      readNames(workbook, SERVANTS_SHEET).filter((name) => servants.some((servant) => servant.name === name)),
      servants.map(({ name }) => name),
    );
  });

  it("refuses an export permission that is on another service", async () => {
    const { serviceId, meetingId } = await seedMeetingWithTwoStudyYears();
    const uid = await seedExporterOf({ serviceId: await seedService() });
    await seedServantAssignment(uid, { serviceId });

    await assertPermissionDenied(uid, meetingId);
  });

  it("refuses an export permission on a study year the meeting is not for", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingOf({ serviceId }, { studyYear: 4 });
    const uid = await seedExporterOf({ serviceId, serviceStudyYear: 5 });
    await seedServantAssignment(uid, { serviceId, serviceStudyYear: 4 });

    await assertPermissionDenied(uid, meetingId);
  });

  it("refuses an export permission on a gender the meeting is not for", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingOf({ serviceId }, { isMale: true });
    const uid = await seedExporterOf({ serviceId, serviceGender: false });
    await seedServantAssignment(uid, { serviceId, serviceGender: true });

    await assertPermissionDenied(uid, meetingId);
  });

  it("gives the holder of a whole-service export permission everyone in the meeting", async () => {
    const { serviceId, meetingId } = await seedMeetingWithTwoStudyYears();

    const workbook = await openExportAs(await seedExporterOf({ serviceId }), { meetingId });

    assert.deepEqual(readNames(workbook, PERSONS_SHEET), ["مينا عادل", "مريم سمير"]);
  });

  it("gives a servant who may export the whole church everyone in the meeting", async () => {
    const { meetingId } = await seedMeetingWithTwoStudyYears();

    const workbook = await openExportAs(await seedChurchWideExporter(), { meetingId });

    assert.deepEqual(readNames(workbook, PERSONS_SHEET), ["مينا عادل", "مريم سمير"]);
  });

  it("leaves out a study year the servant can see but may not export, and says so", async () => {
    const { serviceId, meetingId } = await seedMeetingWithTwoStudyYears();
    const uid = await seedExporterOf({ serviceId, serviceStudyYear: 5 });
    await seedServantAssignment(uid, { serviceId, serviceStudyYear: 4 });

    const workbook = await openExportAs(uid, { meetingId });

    assert.deepEqual(readNames(workbook, PERSONS_SHEET), ["مريم سمير"]);
    assert.equal(
      readDisplayedRow(workbook, SUMMARY_SHEET, "المخدومين المسموح لك بتصديرهم")[1],
      "خامسة ابتدائي (بنين و بنات)",
    );
  });

  it("leaves out the gender the servant can see but may not export", async () => {
    const serviceId = await seedService();
    const meetingId = await seedMeetingOf({ serviceId });
    const boyId = await seedPersonInService(serviceId, { name: "مينا", gender: true });
    await seedPersonInService(serviceId, { name: "مريم", gender: false });
    await recordAttendanceByHand({
      meetingId, personId: boyId, at: FRIDAY_EVENING, recordedBy: await seedHumanUser(),
    });
    const uid = await seedExporterOf({ serviceId, serviceGender: true });
    await seedServantAssignment(uid, { serviceId, serviceGender: false });

    const workbook = await openExportAs(uid, { meetingId });

    assert.deepEqual(readNames(workbook, PERSONS_SHEET), ["مينا"]);
  });

  it("does not let a church-wide reader's export permission on one study year reach the others", async () => {
    const { serviceId, meetingId } = await seedMeetingWithTwoStudyYears();
    const uid = await seedExporterOf({ serviceId, serviceStudyYear: 5 });
    await grantPermissions(uid, "readAllData");

    const workbook = await openExportAs(uid, { meetingId });

    assert.deepEqual(readNames(workbook, PERSONS_SHEET), ["مريم سمير"]);
  });

  it("refuses a group's servant who holds no export permission on it", async () => {
    const groupId = await seedGroup(await seedService());
    const uid = await seedHumanUser();
    await seedServantAssignment(uid, { groupId });

    await assertPermissionDenied(uid, await seedMeetingOf({ groupId }));
  });

  it("refuses an export permission that is on another group", async () => {
    const serviceId = await seedService();
    const [groupId, otherGroupId] = [await seedGroup(serviceId), await seedGroup(serviceId)];
    const uid = await seedExporterOf({ groupId: otherGroupId });
    await seedServantAssignment(uid, { groupId });

    await assertPermissionDenied(uid, await seedMeetingOf({ groupId }));
  });

  it("gives the holder of a group's export permission the group's meeting", async () => {
    const serviceId = await seedService();
    const groupId = await seedGroup(serviceId);
    const meetingId = await seedMeetingOf({ groupId });
    const personId = await seedPersonInGroup({ groupId, serviceId }, { name: "بولا نبيل" });
    await recordAttendanceByHand({
      meetingId,
      personId,
      at: FRIDAY_EVENING,
      recordedBy: await seedHumanUser(),
    });

    const workbook = await openExportAs(await seedExporterOf({ groupId }), { meetingId });

    assert.deepEqual(readNames(workbook, PERSONS_SHEET), ["بولا نبيل"]);
  });

  it("marks a servant's communions as unavailable, not as missing, when the exporter may not see them", async () => {
    const { serviceId, meetingId, recordedBy } = await seedMeetingWithTwoStudyYears();
    const servant = await seedServant("كيرلس", { serviceId });
    await recordSacramentDay("history.kodas_history", servant.personId, "2026-10-02", recordedBy);
    await recordAttendanceByHand({
      meetingId,
      personId: servant.personId,
      at: "2026-10-09T15:00:00Z",
      recordedBy,
      asServant: true,
    });

    const [seenByServiceExporter, seenByChurchWideExporter] = [
      await openExportAs(await seedExporterOf({ serviceId }), { meetingId }),
      await openExportAs(await seedChurchWideExporter(), { meetingId }),
    ];

    const communionDaysColumn = readDisplayedRows(seenByServiceExporter, SERVANTS_SHEET)[2]
      .indexOf("أيام التناول");
    assert.equal(
      readDisplayedRow(seenByServiceExporter, SERVANTS_SHEET, servant.name)[communionDaysColumn],
      "غير متاح",
    );
    assert.ok(readDisplayedRow(seenByServiceExporter, SUMMARY_SHEET, "المتوسط").includes("غير متاح"));
    assert.equal(
      readDisplayedRow(seenByChurchWideExporter, SERVANTS_SHEET, servant.name)[communionDaysColumn],
      "1",
    );
  });
});
