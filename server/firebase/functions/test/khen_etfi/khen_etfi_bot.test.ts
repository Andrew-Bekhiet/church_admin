import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { describe, it } from "node:test";
import { graphqlAs, runSql } from "../support/local_hasura";
import { grantPermission, khenEtfiBot, seedUserAccount } from "../support/khen_etfi_seeds";

const RENAME_USER = `
  mutation renameUser($uid: uuid!, $name: String!) {
    updateAuthUsersData(where: { uid: { _eq: $uid } }, _set: { name: $name }) {
      affectedRows
    }
  }
`;

async function seedServantManagingAllUsers(): Promise<string> {
  const { uid } = await seedUserAccount({ approved: true });

  for (const permission of ["readAllData", "writeAllData", "manageAllUsers"]) {
    await grantPermission(uid, permission);
  }

  return uid;
}

async function nameOfUser(uid: string): Promise<string> {
  const [[name]] = await runSql(`select name from auth.users_data where uid = '${uid}';`);

  return name;
}

describe("the Khen Etfi bot", () => {
  it("shows as «تحديثات من خين اتفي» and holds an auth id no sign-in can claim", async () => {
    const { uid, authId } = await khenEtfiBot();

    assert.equal(await nameOfUser(uid), "تحديثات من خين اتفي");
    assert.equal(authId, "non-human:khen_etfi_bot");
  });

  it("cannot be renamed by a servant who manages every user, who can rename a human user", async () => {
    const servant = await seedServantManagingAllUsers();
    const bot = await khenEtfiBot();
    const human = await seedUserAccount({ approved: true });

    const botRename = await graphqlAs(
      "user",
      RENAME_USER,
      { uid: bot.uid, name: `renamed ${randomUUID()}` },
      servant,
    );
    const humanRename = await graphqlAs(
      "user",
      RENAME_USER,
      { uid: human.uid, name: `renamed ${randomUUID()}` },
      servant,
    );

    assert.deepEqual(botRename.data, { updateAuthUsersData: { affectedRows: 0 } });
    assert.equal(await nameOfUser(bot.uid), "تحديثات من خين اتفي");
    assert.deepEqual(humanRename.data, { updateAuthUsersData: { affectedRows: 1 } });
  });

  it("cannot be granted a permission by a servant who manages every user", async () => {
    const servant = await seedServantManagingAllUsers();
    const bot = await khenEtfiBot();

    const grant = await graphqlAs(
      "user",
      `mutation grantPermission($uid: uuid!) {
        insertAuthUsersPermissionsOne(object: { uid: $uid, permission: "approved" }) { uid }
      }`,
      { uid: bot.uid },
      servant,
    );

    assert.ok(grant.errors && grant.errors.length > 0);
    assert.deepEqual(
      await runSql(`select permission from auth.users_permissions where uid = '${bot.uid}';`),
      [],
    );
  });
});
