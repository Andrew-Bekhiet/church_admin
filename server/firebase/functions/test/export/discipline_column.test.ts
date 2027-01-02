import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { describe, it } from "node:test";
import { exportSheetRowsAsAdmin } from "../support/excel_export";
import { runSql, seedFamily, seedPerson } from "../support/local_hasura";

async function seedPersonWithDiscipline(disciplineName: string): Promise<string> {
  const personId = await seedPerson({ familyId: await seedFamily() });

  await runSql(
    `with qualification as (
       insert into public.qualifications (name) values ('qualification of ${disciplineName}') returning id
     ), discipline as (
       insert into public.disciplines (name, qualification_id)
       select '${disciplineName}', id from qualification returning id
     )
     update public.persons set discipline_id = discipline.id
     from discipline where persons.id = '${personId}';`,
  );

  return personId;
}

describe("excel export", () => {
  it("writes the name of a person's discipline into its own column", async () => {
    const disciplineName = `discipline ${randomUUID()}`;
    const personId = await seedPersonWithDiscipline(disciplineName);

    const [row] = await exportSheetRowsAsAdmin("persons", personId);

    assert.equal(row!["التخصص"], disciplineName);
  });
});
