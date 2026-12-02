import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { describe, it } from "node:test";
import { graphqlAs, runSql } from "../support/local_hasura";
import { grantPermission, khenEtfiAccount, seedUserAccount } from "../support/khen_etfi_seeds";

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

describe("the Khen Etfi account", () => {
  it("shows as «تحديثات من خين اتفي» and holds an auth id no sign-in can claim", async () => {
    const { uid, authId } = await khenEtfiAccount();

    assert.equal(await nameOfUser(uid), "تحديثات من خين اتفي");
    assert.equal(authId, "non-human:khen_etfi_bot");
  });

  it("cannot be renamed by a servant who manages every user, who can rename a human user", async () => {
    const servant = await seedServantManagingAllUsers();
    const account = await khenEtfiAccount();
    const human = await seedUserAccount({ approved: true });

    const accountRename = await graphqlAs(
      "user",
      RENAME_USER,
      { uid: account.uid, name: `renamed ${randomUUID()}` },
      servant,
    );
    const humanRename = await graphqlAs(
      "user",
      RENAME_USER,
      { uid: human.uid, name: `renamed ${randomUUID()}` },
      servant,
    );

    assert.deepEqual(accountRename.data, { updateAuthUsersData: { affectedRows: 0 } });
    assert.equal(await nameOfUser(account.uid), "تحديثات من خين اتفي");
    assert.deepEqual(humanRename.data, { updateAuthUsersData: { affectedRows: 1 } });
  });

  it("cannot be granted a permission by a servant who manages every user", async () => {
    const servant = await seedServantManagingAllUsers();
    const account = await khenEtfiAccount();

    const grant = await graphqlAs(
      "user",
      `mutation grantPermission($uid: uuid!) {
        insertAuthUsersPermissionsOne(object: { uid: $uid, permission: "approved" }) { uid }
      }`,
      { uid: account.uid },
      servant,
    );

    assert.ok(grant.errors && grant.errors.length > 0);
    assert.deepEqual(
      await runSql(`select permission from auth.users_permissions where uid = '${account.uid}';`),
      [],
    );
  });
});
