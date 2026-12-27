import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { describe, it } from "vitest";
import { HasuraRefusal, hasuraDataOrThrow } from "../../../src/platform/hasura/hasura_data_or_throw";
import { whileHasuraFails } from "../../support/faulty_hasura";
import { seedHumanUser } from "../../support/local_hasura";

describe("hasuraDataOrThrow", () => {
  it("answers the data of the user it asks for", async () => {
    const uid = await seedHumanUser();

    assert.deepEqual(await nameOfUser(uid), { authUsersDataByPk: { name: `user ${uid}` } });
  });

  it("answers null for a row that is not there", async () => {
    assert.deepEqual(await nameOfUser(randomUUID()), { authUsersDataByPk: null });
  });

  it("throws the refusal with Hasura's reasons when Hasura refuses", async () => {
    await assert.rejects(nameOfUser("not-a-uuid"), (e) => {
      assert.ok(e instanceof HasuraRefusal);
      assert.match(JSON.stringify(e.graphqlErrors), /uuid/);

      return true;
    });
  });

  it("throws a refusal without reasons when Hasura answers without data", async () => {
    await assert.rejects(
      whileHasuraFails({ getUserName: "answered without data" }, () => nameOfUser(randomUUID())),
      (e) => e instanceof HasuraRefusal && e.graphqlErrors.length === 0,
    );
  });
});

function nameOfUser(uid: string) {
  return hasuraDataOrThrow({
    query: "query getUserName($uid: uuid!) { authUsersDataByPk(uid: $uid) { name } }",
    variables: { uid },
    operationName: "getUserName",
  });
}
