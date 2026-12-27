import assert from "node:assert/strict";
import { before, beforeEach, describe, it } from "node:test";
import { type CellObject, utils, type WorkBook, type WorkSheet } from "xlsx";
import {
  seedChurchWideExporter,
  seedExporterOf,
  seedMeetingOf,
  seedPersonInService,
  seedServant,
} from "../support/attendance_export_seeds";
import {
  exportAs,
  LOG_SHEET,
  openExportAs,
  PERSONS_SHEET,
  readDisplayedRow,
  readDisplayedRows,
  readNames,
  SERVANTS_SHEET,
  SUMMARY_SHEET,
} from "../support/attendance_export_workbook";
import { recordSacramentDay, rowWhere } from "../support/khen_etfi_seeds";
import {
  ensureStudyYearsAndPersonTypesExist,
  recordAttendanceByHand,
  runSql,
  seedGroup,
  seedHumanUser,
  seedService,
  softDeletePerson,
} from "../support/local_hasura";

const SECOND_OF_OCTOBER = "2026-10-02";
const NINTH_OF_OCTOBER = "2026-10-09";

const formatUtcInstant = (day: string, utcTime = "15:05:00") => `${day}T${utcTime}Z`;

describe("the attendance workbook", () => {
  let exporter: string;
  let recordedBy: string;
  let serviceId: string;
  let meetingId: string;

  const attend = (personId: string, at: string, asServant = false) =>
    recordAttendanceByHand({ meetingId, personId, at, recordedBy, asServant });
  const takeCommunion = (personId: string, day: string) =>
    recordSacramentDay("history.kodas_history", personId, day, recordedBy);

  before(async () => {
    await ensureStudyYearsAndPersonTypesExist();
    [exporter, recordedBy] = [await seedChurchWideExporter(), await seedHumanUser()];
  });

  beforeEach(async () => {
    serviceId = await seedService();
    meetingId = await seedMeetingOf({ serviceId }, { name: "اجتماع الجمعة" });
  });

  describe("columns", () => {
    it("merges each day the meeting was held over its attendance and communion, and skips every other day", async () => {
      const personId = await seedPersonInService(serviceId, { name: "مينا عادل", studyYear: 4 });
      await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER));
      await attend(personId, formatUtcInstant(NINTH_OF_OCTOBER));

      const workbook = await openExportAs(exporter, { meetingId });

      const [, daysRow, headersRow] = readDisplayedRows(workbook, PERSONS_SHEET);
      assert.deepEqual(headersRow, [
        "الاسم", "السنة الدراسية", "النوع",
        "أيام الحضور", "نسبة الحضور", "أيام التناول",
        "الحضور", "التناول", "الحضور", "التناول",
      ]);
      assert.deepEqual(readExcelDays(workbook, PERSONS_SHEET, ["G2", "I2"]), [
        SECOND_OF_OCTOBER,
        NINTH_OF_OCTOBER,
      ]);
      assert.equal(daysRow.length, headersRow.length);
      assert.deepEqual(
        readMergedRanges(workbook, PERSONS_SHEET).filter((range) => /^[GI]/.test(range)),
        ["G2:H2", "I2:J2"],
      );
    });

    it("leaves out attendance and communion outside the period and the days of the meeting", async () => {
      const personId = await seedPersonInService(serviceId, { name: "مينا عادل" });
      for (const day of ["2026-09-25", SECOND_OF_OCTOBER, NINTH_OF_OCTOBER, "2026-10-16"]) {
        await attend(personId, formatUtcInstant(day));
      }
      const dayWithoutMeeting = "2026-10-04";
      await takeCommunion(personId, dayWithoutMeeting);

      const workbook = await openExportAs(exporter, {
        meetingId, dayFrom: SECOND_OF_OCTOBER, dayTo: NINTH_OF_OCTOBER,
      });

      assert.deepEqual(
        readDisplayedRow(workbook, PERSONS_SHEET, "مينا عادل").slice(3),
        ["2", "100%", "0", "6:05 PM", "-", "6:05 PM", "-"],
      );
      const [, ...logRows] = readDisplayedRows(workbook, LOG_SHEET);
      assert.equal(logRows.length, 2);
    });

    it("shows a single day as two plain columns", async () => {
      const personId = await seedPersonInService(serviceId, {
        name: "مينا عادل", studyYear: 4, gender: true,
      });
      await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER));
      await takeCommunion(personId, SECOND_OF_OCTOBER);

      const workbook = await openExportAs(exporter, {
        meetingId,
        dayFrom: SECOND_OF_OCTOBER,
        dayTo: SECOND_OF_OCTOBER,
      });

      const [, headersRow, personRow] = readDisplayedRows(workbook, PERSONS_SHEET);
      assert.deepEqual(headersRow, [
        "الاسم", "السنة الدراسية", "النوع", "وقت الحضور", "التناول",
      ]);
      assert.deepEqual(personRow, [
        "مينا عادل", "رابعة ابتدائي", "ذكر", "6:05 PM", "✓",
      ]);
      assert.deepEqual(readMergedRanges(workbook, PERSONS_SHEET), []);
    });

    it("puts an attendance after midnight in Cairo under the Cairo day, at the Cairo time", async () => {
      const personId = await seedPersonInService(serviceId, { name: "مينا عادل" });
      await attend(personId, formatUtcInstant("2026-10-01", "21:30:00"));

      const workbook = await openExportAs(exporter, { meetingId });

      assert.deepEqual(readExcelDays(workbook, PERSONS_SHEET, ["B1"]), [SECOND_OF_OCTOBER]);
      assert.equal(workbook.Sheets[PERSONS_SHEET]["D3"].v, 0.5 / 24);
    });

    it("opens right to left with the name and the headers frozen", async () => {
      const personId = await seedPersonInService(serviceId, { name: "مينا عادل" });
      await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER));
      await attend(personId, formatUtcInstant(NINTH_OF_OCTOBER));

      const workbook = await openExportAs(exporter, { meetingId });

      const personsSheetXml = readSheetXml(workbook, PERSONS_SHEET);
      assert.match(personsSheetXml, /rightToLeft="1"/);
      assert.match(personsSheetXml, /<pane[^>]*topLeftCell="B4"/);
    });

    it("freezes a column of every sheet that freezes rows, so Excel for Mac can reach its first columns", async () => {
      const personId = await seedPersonInService(serviceId, { name: "مينا عادل" });
      await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER));

      const workbook = await openExportAs(exporter, { meetingId });

      const panes = workbook.SheetNames.flatMap((sheet) => readSheetXml(workbook, sheet).match(/<pane[^>]*>/) ?? []);
      assert.equal(panes.length, 2);
      for (const pane of panes) assert.match(pane, / xSplit="1"/);
    });
  });

  describe("people", () => {
    it("lists persons by study year and then by name, with their year and gender", async () => {
      const attended = await seedPersonInService(serviceId, { name: "مينا", studyYear: 5, gender: true });
      await seedPersonInService(serviceId, { name: "يوسف", studyYear: 4, gender: true });
      await seedPersonInService(serviceId, { name: "أغابي", studyYear: 4, gender: false });
      await seedPersonInService(serviceId, { name: "بولا", studyYear: null, gender: true });
      await attend(attended, formatUtcInstant(SECOND_OF_OCTOBER));

      const workbook = await openExportAs(exporter, { meetingId });

      assert.deepEqual(
        readDisplayedRows(workbook, PERSONS_SHEET).slice(2).map((row) => row.slice(0, 3)),
        [
          ["أغابي", "رابعة ابتدائي", "أنثى"],
          ["يوسف", "رابعة ابتدائي", "ذكر"],
          ["مينا", "خامسة ابتدائي", "ذكر"],
          ["بولا", "بدون سنة دراسية", "ذكر"],
        ],
      );
    });

    it("marks an absent person, and still shows a communion he took that day", async () => {
      const present = await seedPersonInService(serviceId, { name: "مينا" });
      const absent = await seedPersonInService(serviceId, { name: "يوسف" });
      await attend(present, formatUtcInstant(SECOND_OF_OCTOBER));
      await attend(present, formatUtcInstant(NINTH_OF_OCTOBER));
      await takeCommunion(absent, NINTH_OF_OCTOBER);

      const workbook = await openExportAs(exporter, { meetingId });

      assert.deepEqual(
        readDisplayedRow(workbook, PERSONS_SHEET, "يوسف").slice(3),
        ["0", "0%", "1", "-", "-", "-", "✓"],
      );
    });

    it("keeps the attendance of someone who left the meeting without calling him absent", async () => {
      const stayed = await seedPersonInService(serviceId, { name: "يوسف" });
      const left = await seedPersonInService(serviceId, { name: "بولا" });
      await attend(left, formatUtcInstant(SECOND_OF_OCTOBER));
      await attend(stayed, formatUtcInstant(NINTH_OF_OCTOBER));
      await runSql(`delete from public.persons_services where person_id = '${left}';`);

      const workbook = await openExportAs(exporter, { meetingId });

      assert.deepEqual(readNames(workbook, PERSONS_SHEET), ["يوسف", "بولا"]);
      assert.deepEqual(
        readDisplayedRow(workbook, PERSONS_SHEET, "بولا").slice(3),
        ["1", "", "0", "6:05 PM", "", "", ""],
      );
    });

    it("exports an archived meeting with everyone whose attendance was recorded", async () => {
      const personId = await seedPersonInService(serviceId, { name: "مينا" });
      await seedPersonInService(serviceId, { name: "يوسف" });
      await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER));
      await runSql(`update history.meetings set is_archived = true where id = '${meetingId}';`);

      const workbook = await openExportAs(exporter, { meetingId });

      assert.deepEqual(readNames(workbook, PERSONS_SHEET), ["مينا"]);
      assert.match(
        readDisplayedRow(workbook, SUMMARY_SHEET, "حالة الاجتماع")[1],
        /مؤرشف/,
      );
    });

    it("says how many attendances belong to deleted people instead of dropping them silently", async () => {
      const kept = await seedPersonInService(serviceId, { name: "مينا" });
      const deleted = await seedPersonInService(serviceId, { name: "يوسف" });
      await attend(kept, formatUtcInstant(SECOND_OF_OCTOBER));
      await attend(deleted, formatUtcInstant(SECOND_OF_OCTOBER));
      await attend(deleted, formatUtcInstant(NINTH_OF_OCTOBER));
      await softDeletePerson(deleted);

      const workbook = await openExportAs(exporter, { meetingId });

      assert.deepEqual(readNames(workbook, PERSONS_SHEET), ["مينا"]);
      assert.match(
        readDisplayedRow(workbook, SUMMARY_SHEET, "سجلات حضور غير مدرجة")[1],
        /^2 /,
      );
    });

    it("says how many attendances a scoped exporter can no longer see, by the chosen filters", async () => {
      const [stayed, left, leftOfAnotherYear] = [
        await seedPersonInService(serviceId, { name: "مينا", studyYear: 4 }),
        await seedPersonInService(serviceId, { name: "يوسف", studyYear: 4 }),
        await seedPersonInService(serviceId, { name: "بولا", studyYear: 5 }),
      ];
      for (const personId of [stayed, left, leftOfAnotherYear]) {
        await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER));
      }
      await runSql(
        `delete from public.persons_services where person_id in ('${left}', '${leftOfAnotherYear}');`,
      );
      const scopedExporter = await seedExporterOf({ serviceId });

      const [everyone, fourthYear] = [
        await openExportAs(scopedExporter, { meetingId }),
        await openExportAs(scopedExporter, { meetingId, studyYears: [4] }),
      ];

      const unlistedIn = (workbook: WorkBook) =>
        readDisplayedRow(workbook, SUMMARY_SHEET, "سجلات حضور غير مدرجة")[1].split(" ")[0];
      assert.deepEqual(readNames(everyone, PERSONS_SHEET), ["مينا"]);
      assert.deepEqual([unlistedIn(everyone), unlistedIn(fourthYear)], ["2", "1"]);
    });

    it("does not count people left out by a filter as deleted", async () => {
      const chosen = await seedPersonInService(serviceId, { name: "مينا", studyYear: 4 });
      const leftOut = await seedPersonInService(serviceId, { name: "يوسف", studyYear: 5 });
      await attend(chosen, formatUtcInstant(SECOND_OF_OCTOBER));
      await attend(leftOut, formatUtcInstant(SECOND_OF_OCTOBER));

      const workbook = await openExportAs(exporter, { meetingId, studyYears: [4] });

      const labels = readDisplayedRows(workbook, SUMMARY_SHEET).map(([label]) => label);
      assert.ok(!labels.includes("سجلات حضور غير مدرجة"));
    });

    it("writes a name that looks like a formula as text", async () => {
      const name = "=HYPERLINK(\"https://example.com\",\"مينا\")";
      const personId = await seedPersonInService(serviceId, { name });
      await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER));

      const workbook = await openExportAs(exporter, { meetingId });

      const nameCell = workbook.Sheets[PERSONS_SHEET]["A3"];
      assert.deepEqual(
        { type: nameCell.t, value: nameCell.v, formula: nameCell.f },
        { type: "s", value: name, formula: undefined },
      );
    });
  });

  describe("servants", () => {
    it("shows the years and genders a servant administers in the meeting's service only", async () => {
      const servant = await seedServant(
        "كيرلس",
        { serviceId, serviceStudyYear: 5, serviceGender: true },
        { serviceId, serviceStudyYear: 4, serviceGender: true },
        { serviceId: await seedService(), serviceStudyYear: 6, serviceGender: false },
      );
      const wholeServiceServant = await seedServant("مارينا", { serviceId });
      await attend(servant.personId, formatUtcInstant(SECOND_OF_OCTOBER), true);

      const workbook = await openExportAs(exporter, { meetingId });

      const [, headersRow] = readDisplayedRows(workbook, SERVANTS_SHEET);
      assert.deepEqual(headersRow.slice(0, 3), [
        "الاسم", "السنة الدراسية المسؤول عنها", "نوع المخدومين المسؤول عنهم",
      ]);
      assert.deepEqual(
        readDisplayedRow(workbook, SERVANTS_SHEET, servant.name).slice(1, 3),
        ["رابعة ابتدائي، خامسة ابتدائي", "بنين"],
      );
      assert.deepEqual(
        readDisplayedRow(workbook, SERVANTS_SHEET, wholeServiceServant.name).slice(1, 3),
        ["كل السنوات الدراسية", "بنين و بنات"],
      );
    });

    it("leaves out the years a servant administers outside the study year the meeting is for", async () => {
      meetingId = await seedMeetingOf({ serviceId }, { studyYear: 4 });
      const servant = await seedServant(
        "كيرلس",
        { serviceId, serviceStudyYear: 4 },
        { serviceId, serviceStudyYear: 5 },
      );
      const wholeServiceServant = await seedServant("مارينا", { serviceId });
      await attend(servant.personId, formatUtcInstant(SECOND_OF_OCTOBER), true);

      const workbook = await openExportAs(exporter, { meetingId });

      for (const { name } of [servant, wholeServiceServant]) {
        assert.equal(readDisplayedRow(workbook, SERVANTS_SHEET, name)[1], "رابعة ابتدائي");
      }
    });

    it("has no study year or gender columns for the servants of a group", async () => {
      const groupId = await seedGroup(serviceId);
      meetingId = await seedMeetingOf({ groupId });
      const servant = await seedServant("كيرلس", { groupId });
      await attend(servant.personId, formatUtcInstant(SECOND_OF_OCTOBER), true);

      const workbook = await openExportAs(exporter, { meetingId });

      const [[countAndDay], headersRow] = readDisplayedRows(workbook, SERVANTS_SHEET);
      assert.deepEqual(headersRow, ["الاسم", "وقت الحضور", "التناول"]);
      assert.equal(countAndDay, "العدد: 1 - 2 أكتوبر 2026");
    });

    it("counts the attendance of a deleted servant without naming him", async () => {
      const [servant, deleted] = [
        await seedServant("كيرلس", { serviceId }),
        await seedServant("مارينا", { serviceId }),
      ];
      await attend(servant.personId, formatUtcInstant(SECOND_OF_OCTOBER), true);
      await attend(deleted.personId, formatUtcInstant(SECOND_OF_OCTOBER), true);
      await softDeletePerson(deleted.personId);

      const workbook = await openExportAs(exporter, { meetingId });

      assert.deepEqual(readNames(workbook, SERVANTS_SHEET), [servant.name]);
      assert.match(readDisplayedRow(workbook, SUMMARY_SHEET, "سجلات حضور غير مدرجة")[1], /^1 /);
    });

    it("lists servants by name", async () => {
      const [yousef, abanoub] = [
        await seedServant("يوسف", { serviceId }),
        await seedServant("أبانوب", { serviceId }),
      ];
      await attend(yousef.personId, formatUtcInstant(SECOND_OF_OCTOBER), true);

      const workbook = await openExportAs(exporter, { meetingId });

      assert.deepEqual(readNames(workbook, SERVANTS_SHEET), [abanoub.name, yousef.name]);
    });

    it("keeps every servant of a group whatever study year or gender is chosen", async () => {
      const groupId = await seedGroup(serviceId);
      meetingId = await seedMeetingOf({ groupId });
      const servant = await seedServant("كيرلس", { groupId });
      await attend(servant.personId, formatUtcInstant(SECOND_OF_OCTOBER), true);

      const workbook = await openExportAs(exporter, {
        meetingId, studyYears: [4], isMale: false,
      });

      assert.deepEqual(readNames(workbook, SERVANTS_SHEET), [servant.name]);
    });

    it("keeps a servant who no longer serves in the meeting, even when a study year is chosen", async () => {
      const servant = await seedServant("كيرلس", { serviceId });
      await attend(servant.personId, formatUtcInstant(SECOND_OF_OCTOBER), true);
      await runSql(`delete from auth.users_admin_on where uid = '${servant.uid}';`);

      const workbook = await openExportAs(exporter, { meetingId, studyYears: [4] });

      assert.deepEqual(readNames(workbook, SERVANTS_SHEET), [servant.name]);
    });
  });

  describe("filters", () => {
    async function seedAttendingPersonsAndServants() {
      const fourthYearGirl = await seedPersonInService(serviceId, {
        name: "مريم", studyYear: 4, gender: false,
      });
      await seedPersonInService(serviceId, { name: "مينا", studyYear: 4, gender: true });
      await seedPersonInService(serviceId, { name: "أغابي", studyYear: 5, gender: false });
      const servants = {
        ofFourthYear: await seedServant("كيرلس", { serviceId, serviceStudyYear: 4 }),
        ofFifthYear: await seedServant("مارينا", { serviceId, serviceStudyYear: 5 }),
      };
      await attend(fourthYearGirl, formatUtcInstant(SECOND_OF_OCTOBER));

      return servants;
    }

    it("keeps only the chosen study year and gender, and the servants of that year", async () => {
      const servants = await seedAttendingPersonsAndServants();

      const workbook = await openExportAs(exporter, {
        meetingId,
        studyYears: [4],
        isMale: false,
      });

      assert.deepEqual(readNames(workbook, PERSONS_SHEET), ["مريم"]);
      assert.deepEqual(readNames(workbook, SERVANTS_SHEET), [servants.ofFourthYear.name]);
    });

    it("leaves out the servants of the other gender", async () => {
      const [ofGirls] = [
        await seedServant("مارينا", { serviceId, serviceGender: false }),
        await seedServant("كيرلس", { serviceId, serviceGender: true }),
      ];
      await attend(ofGirls.personId, formatUtcInstant(SECOND_OF_OCTOBER), true);

      const workbook = await openExportAs(exporter, { meetingId, isMale: false });

      assert.deepEqual(readNames(workbook, SERVANTS_SHEET), [ofGirls.name]);
    });

    it("does not call the attendance of persons unlisted when only servants are chosen", async () => {
      await seedAttendingPersonsAndServants();

      const workbook = await openExportAs(exporter, { meetingId, audience: "onlyServants" });

      const labels = readDisplayedRows(workbook, SUMMARY_SHEET).map(([label]) => label);
      assert.ok(!labels.includes("سجلات حضور غير مدرجة"));
    });

    it("says that servants were chosen even when none of them matches", async () => {
      const personId = await seedPersonInService(serviceId, { name: "مينا", studyYear: 6 });
      await seedServant("كيرلس", { serviceId, serviceStudyYear: 4 });
      await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER));

      const workbook = await openExportAs(exporter, { meetingId, studyYears: [6] });

      assert.deepEqual(workbook.SheetNames, [SUMMARY_SHEET, PERSONS_SHEET, LOG_SHEET]);
      assert.equal(
        readDisplayedRow(workbook, SUMMARY_SHEET, "الفئة")[1],
        `${PERSONS_SHEET} و${SERVANTS_SHEET}`,
      );
    });

    for (const [audience, sheets] of [
      ["onlyPersons", [SUMMARY_SHEET, PERSONS_SHEET, LOG_SHEET]],
      ["onlyServants", [SUMMARY_SHEET, SERVANTS_SHEET, LOG_SHEET]],
      ["personsAndServants", [SUMMARY_SHEET, PERSONS_SHEET, SERVANTS_SHEET, LOG_SHEET]],
    ] as const) {
      it(`has the sheets of ${audience}`, async () => {
        await seedAttendingPersonsAndServants();

        const workbook = await openExportAs(exporter, { meetingId, audience });

        assert.deepEqual(workbook.SheetNames, sheets);
      });

      it(`links the summary to every other sheet of ${audience}`, async () => {
        await seedAttendingPersonsAndServants();

        const workbook = await openExportAs(exporter, { meetingId, audience });

        assert.deepEqual(
          readLinkTargets(workbook, SUMMARY_SHEET),
          sheets.slice(1).map((sheet) => `#'${sheet}'!A1`),
        );
      });
    }

    it("shows a day everyone chosen was absent from, because the meeting was held", async () => {
      const servants = await seedAttendingPersonsAndServants();
      await attend(servants.ofFifthYear.personId, formatUtcInstant(NINTH_OF_OCTOBER), true);

      const workbook = await openExportAs(exporter, { meetingId, audience: "onlyPersons" });

      assert.deepEqual(
        readDisplayedRow(workbook, PERSONS_SHEET, "مريم").slice(6),
        ["6:05 PM", "-", "-", "-"],
      );
    });

    it("refuses a period without a single meeting day", async () => {
      await seedAttendingPersonsAndServants();

      await assert.rejects(
        exportAs(exporter, { meetingId, dayFrom: NINTH_OF_OCTOBER }),
        { code: "failed-precondition", details: { reason: "no-attendance-days" } },
      );
    });

    it("refuses filters that match nobody", async () => {
      await seedAttendingPersonsAndServants();

      await assert.rejects(
        exportAs(exporter, { meetingId, studyYears: [6] }),
        { code: "failed-precondition", details: { reason: "no-matching-people" } },
      );
    });
  });

  describe("counts and raw rows", () => {
    async function openExportWithTwoDays() {
      const [mina, yousef] = [
        await seedPersonInService(serviceId, { name: "مينا", studyYear: 4 }),
        await seedPersonInService(serviceId, { name: "يوسف", studyYear: 5 }),
      ];
      await attend(yousef, formatUtcInstant(SECOND_OF_OCTOBER, "15:00:00"));
      await attend(mina, formatUtcInstant(SECOND_OF_OCTOBER, "15:30:00"));
      await attend(mina, formatUtcInstant(NINTH_OF_OCTOBER, "15:15:00"));
      await takeCommunion(mina, SECOND_OF_OCTOBER);
      await takeCommunion(yousef, NINTH_OF_OCTOBER);

      return { mina, yousef, workbook: await openExportAs(exporter, { meetingId }) };
    }

    it("counts the people and each day's attendance and communions above the days", async () => {
      const { workbook } = await openExportWithTwoDays();

      const [countsRow] = readDisplayedRows(workbook, PERSONS_SHEET);
      assert.deepEqual(
        [countsRow[0], ...countsRow.slice(6)],
        ["العدد: 2", "2 حاضر", "1 تناول", "1 حاضر", "1 تناول"],
      );
    });

    it("recounts, when filtered, only the numbers in the rows of the people", async () => {
      const { workbook } = await openExportWithTwoDays();

      const sheet = workbook.Sheets[PERSONS_SHEET];
      for (const [address, count] of [["G1", 2], ["H1", 1], ["I1", 1], ["J1", 1]] as const) {
        const [, rangeOfVisibleNumbers] = sheet[address].f!
          .match(/^SUBTOTAL\(102,([A-Z]+\d+:[A-Z]+\d+)\)$/)!;
        assert.equal(countNumbersIn(sheet, rangeOfVisibleNumbers), count);
      }
    });

    it("counts each person's days", async () => {
      const { workbook } = await openExportWithTwoDays();

      assert.deepEqual(
        readDisplayedRow(workbook, PERSONS_SHEET, "مينا").slice(3, 6),
        ["2", "100%", "1"],
      );
      assert.deepEqual(
        readDisplayedRow(workbook, PERSONS_SHEET, "يوسف").slice(3, 6),
        ["1", "50%", "1"],
      );
    });

    it("summarises each day and their average", async () => {
      const { workbook } = await openExportWithTwoDays();

      const rows = readDisplayedRows(workbook, SUMMARY_SHEET);
      const firstDayRowIndex = rows.findIndex(([label]) => label === "اليوم") + 1;
      assert.deepEqual(
        rows.slice(firstDayRowIndex, firstDayRowIndex + 3).map((row) => row.slice(1, 3)),
        [["2", "1"], ["1", "1"], ["1.5", "1.0"]],
      );
    });

    it("logs one row per person and day, with a communion taken without attending", async () => {
      const { mina, yousef, workbook } = await openExportWithTwoDays();

      const [headersRow, ...rows] = readDisplayedRows(workbook, LOG_SHEET);
      const cellsUnder = (...headers: string[]) =>
        rows.map((row) => headers.map((header) => row[headersRow.indexOf(header)]));
      assert.deepEqual(
        cellsUnder("id", "وقت الحضور", "حضور", "تناول", "الفئة"),
        [
          [yousef, "6:00 PM", "1", "0", "مخدوم"],
          [mina, "6:30 PM", "1", "1", "مخدوم"],
          [mina, "6:15 PM", "1", "0", "مخدوم"],
          [yousef, "", "0", "1", "مخدوم"],
        ],
      );
      assert.deepEqual(readExcelDays(workbook, LOG_SHEET, ["A2", "A3", "A4", "A5"]), [
        SECOND_OF_OCTOBER, SECOND_OF_OCTOBER, NINTH_OF_OCTOBER, NINTH_OF_OCTOBER,
      ]);
    });
  });

  it("logs who recorded each attendance", async () => {
    const [mina, yousef] = [
      await seedPersonInService(serviceId, { name: "مينا" }),
      await seedPersonInService(serviceId, { name: "يوسف" }),
    ];
    const [marina, kyrillos] = [await seedServant("مارينا"), await seedServant("كيرلس")];
    for (const [personId, recorder] of [[mina, marina], [yousef, kyrillos]] as const) {
      await recordAttendanceByHand({
        meetingId, personId, at: formatUtcInstant(SECOND_OF_OCTOBER), recordedBy: recorder.uid,
      });
    }

    const workbook = await openExportAs(exporter, { meetingId });

    const [headersRow, ...rows] = readDisplayedRows(workbook, LOG_SHEET);
    const [nameColumn, recorderColumn] = ["الاسم", "الخادم الذي سجل"]
      .map((header) => headersRow.indexOf(header));
    assert.deepEqual(
      Object.fromEntries(rows.map((row) => [row[nameColumn], row[recorderColumn]])),
      { "مينا": await fetchAccountName(marina.uid), "يوسف": await fetchAccountName(kyrillos.uid) },
    );
  });

  it("logs servants after persons, with the year and gender they serve", async () => {
    const personId = await seedPersonInService(serviceId, {
      name: "مينا", studyYear: 5, gender: true,
    });
    const servant = await seedServant("مارينا", {
      serviceId, serviceStudyYear: 4, serviceGender: false,
    });
    await attend(servant.personId, formatUtcInstant(SECOND_OF_OCTOBER, "14:00:00"), true);
    await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER, "15:00:00"));

    const workbook = await openExportAs(exporter, { meetingId });

    const [headersRow, ...rows] = readDisplayedRows(workbook, LOG_SHEET);
    const columns = ["الاسم", "الفئة", "السنة الدراسية", "النوع", "وقت الحضور"]
      .map((header) => headersRow.indexOf(header));
    assert.deepEqual(rows.map((row) => columns.map((column) => row[column])), [
      ["مينا", "مخدوم", "خامسة ابتدائي", "ذكر", "6:00 PM"],
      [servant.name, "خادم", "رابعة ابتدائي", "بنات", "5:00 PM"],
    ]);
  });

  describe("printing", () => {
    it("fits a single day to the page's width on as many pages as it needs, under the same headers", async () => {
      const personId = await seedPersonInService(serviceId, { name: "مينا" });
      await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER));

      const workbook = await openExportAs(exporter, { meetingId });

      assert.match(readSheetXml(workbook, PERSONS_SHEET), /<pageSetUpPr fitToPage="1"\/>/);
      assertPageSetup(workbook, { orientation: "portrait", fitToWidth: "1", fitToHeight: "0" });
      assert.ok(Number(readElementAttributes(workbook, PERSONS_SHEET, "pageMargins").top) > 0);
      assert.deepEqual(readPrintTitles(workbook, PERSONS_SHEET), [
        `'${PERSONS_SHEET}'!$A:$A,'${PERSONS_SHEET}'!$1:$2`,
      ]);
    });

    it("spreads more days than one page can show over several readable pages", async () => {
      const personId = await seedPersonInService(serviceId, { name: "مينا" });
      for (const day of ["02", "03", "04", "05", "06", "07", "08"]) {
        await attend(personId, formatUtcInstant(`2026-10-${day}`));
      }

      const workbook = await openExportAs(exporter, { meetingId });

      assertPageSetup(workbook, { orientation: "landscape", scale: "80" });
      assert.doesNotMatch(readSheetXml(workbook, PERSONS_SHEET), /fitToPage/);
      assert.deepEqual(readPrintTitles(workbook, PERSONS_SHEET), [
        `'${PERSONS_SHEET}'!$A:$A,'${PERSONS_SHEET}'!$1:$3`,
      ]);
    });
  });

  it("keeps the 120 bytes of a long meeting name that a phone's file system has room for, and never half an emoji", async () => {
    const longestKept = "ا".repeat(58) + "🎉";
    meetingId = await seedMeetingOf({ serviceId }, { name: `${longestKept}🎉` });
    const personId = await seedPersonInService(serviceId, { name: "مينا" });
    await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER));

    const { fileName } = await exportAs(exporter, {
      meetingId, dayFrom: SECOND_OF_OCTOBER, dayTo: SECOND_OF_OCTOBER,
    });

    assert.equal(fileName, `حضور ${longestKept} ${SECOND_OF_OCTOBER}.xlsx`);
  });

  it("is named after the meeting and the period, without characters a phone cannot save", async () => {
    meetingId = await seedMeetingOf({ serviceId }, { name: "اجتماع أولى/ثانية: بنين" });
    const personId = await seedPersonInService(serviceId, { name: "مينا" });
    await attend(personId, formatUtcInstant(SECOND_OF_OCTOBER));

    const { fileName } = await exportAs(exporter, {
      meetingId, dayFrom: "2026-10-01", dayTo: "2026-10-31",
    });

    assert.equal(
      fileName,
      "حضور اجتماع أولى ثانية بنين 2026-10-01 إلى 2026-10-31.xlsx",
    );
  });
});

async function fetchAccountName(uid: string): Promise<string> {
  const { name } = await rowWhere("auth.users_data", `uid = '${uid}'`);

  return String(name);
}

function readExcelDays(workbook: WorkBook, sheet: string, addresses: string[]): string[] {
  const dayZero = Date.UTC(1899, 11, 30);
  const millisPerDay = 24 * 60 * 60 * 1000;

  return addresses.map((address) =>
    new Date(dayZero + workbook.Sheets[sheet][address].v * millisPerDay)
      .toISOString()
      .slice(0, 10)
  );
}

function readMergedRanges(workbook: WorkBook, sheet: string): string[] {
  const getColumnName = (index: number) => String.fromCharCode("A".charCodeAt(0) + index);

  return (workbook.Sheets[sheet]["!merges"] ?? []).map(({ s, e }) =>
    `${getColumnName(s.c)}${s.r + 1}:${getColumnName(e.c)}${e.r + 1}`
  );
}

function countNumbersIn(sheet: WorkSheet, range: string): number {
  const { s, e } = utils.decode_range(range);
  const rows = Array.from({ length: e.r - s.r + 1 }, (_, index) => s.r + index);

  return rows.filter((r) => sheet[utils.encode_cell({ r, c: s.c })]?.t === "n").length;
}

function readElementAttributes(
  workbook: WorkBook,
  sheet: string,
  tag: string,
): Record<string, string> {
  const [element] = readSheetXml(workbook, sheet).match(new RegExp(`<${tag} [^>]*>`))!;

  return Object.fromEntries(
    [...element.matchAll(/(\w+)="([^"]*)"/g)].map(([, name, value]) => [name, value]),
  );
}

function assertPageSetup(workbook: WorkBook, expected: Record<string, string>): void {
  assert.deepEqual(readElementAttributes(workbook, PERSONS_SHEET, "pageSetup"), {
    paperSize: "9",
    ...expected,
  });
}

function readPrintTitles(workbook: WorkBook, sheet: string): string[] {
  return (workbook.Workbook?.Names ?? [])
    .filter(({ Name, Sheet }) =>
      Name === "_xlnm.Print_Titles" && Sheet === workbook.SheetNames.indexOf(sheet)
    )
    .map(({ Ref }) => Ref);
}

function readLinkTargets(workbook: WorkBook, sheet: string): string[] {
  const targets = Object.values(workbook.Sheets[sheet])
    .map((cell: CellObject) => cell.l?.Target)
    .filter((target) => target !== undefined);

  return [...new Set(targets)];
}

function readSheetXml(workbook: WorkBook, sheet: string): string {
  const { files } = workbook as WorkBook & {
    files: Record<string, { content: Uint8Array }>;
  };
  const sheetNumber = workbook.SheetNames.indexOf(sheet) + 1;

  return Buffer.from(files[`xl/worksheets/sheet${sheetNumber}.xml`].content).toString();
}
