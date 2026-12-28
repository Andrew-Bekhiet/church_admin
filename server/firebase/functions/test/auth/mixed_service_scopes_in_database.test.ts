import assert from "node:assert/strict";
import { before, describe, it } from "node:test";
import { grantPermission, rowsWhere, seedServantAssignment } from "../support/khen_etfi_seeds";
import {
  ensureStudyYearsAndPersonTypesExist,
  graphqlAs,
  seedHumanUser,
  seedService,
} from "../support/local_hasura";

async function seedManagerOfAllUsers(): Promise<string> {
  const uid = await seedHumanUser();
  for (const permission of ["readAllData", "writeAllData", "manageAllUsers"]) {
    await grantPermission(uid, permission);
  }

  return uid;
}

async function saveScopesAsTheAppDoes(servant: string, { removed = [], added }: {
  removed?: string[];
  added: object[];
}) {
  const { errors } = await graphqlAs(
    "user",
    `mutation($removed: [uuid!]!, $added: [AuthUsersAdminOnInsertInput!]!) {
      deleteAuthUsersAdminOn(where: { permissionId: { _in: $removed } }) { affectedRows }
      insertAuthUsersAdminOn(objects: $added) { affectedRows }
    }`,
    { removed, added: added.map((scope) => ({ uid: servant, ...scope })) },
    await seedManagerOfAllUsers(),
  );

  return errors?.map(({ message }) => message).join() ?? null;
}

async function loadServantScopeStudyYears(servant: string) {
  const scopes = await rowsWhere("auth.users_admin_on", `uid = '${servant}'`);

  return scopes.map((scope) => scope.service_study_year).sort();
}

describe("a servant's scopes in one service", () => {
  before(ensureStudyYearsAndPersonTypesExist);

  it("are refused by the server when they hold the whole service and one of its study years", async () => {
    const [servant, adminOnService] = [await seedHumanUser(), await seedService()];
    await seedServantAssignment(servant, { serviceId: adminOnService });

    const error = await saveScopesAsTheAppDoes(servant, {
      added: [{ adminOnService, serviceStudyYear: 5 }],
    });

    assert.match(error ?? "", /users_admin_on_whole_service_excludes_its_study_years/);
    assert.deepEqual(await loadServantScopeStudyYears(servant), [null]);
  });

  it("can go from the whole service to two of its study years in one save, and back", async () => {
    const [servant, adminOnService] = [await seedHumanUser(), await seedService()];
    const wholeService = await seedServantAssignment(servant, { serviceId: adminOnService });

    assert.equal(
      await saveScopesAsTheAppDoes(servant, {
        removed: [wholeService],
        added: [
          { adminOnService, serviceStudyYear: 5 },
          { adminOnService, serviceStudyYear: 6 },
        ],
      }),
      null,
    );
    assert.deepEqual(await loadServantScopeStudyYears(servant), [5, 6]);

    const studyYearScopes = await rowsWhere("auth.users_admin_on", `uid = '${servant}'`);
    assert.equal(
      await saveScopesAsTheAppDoes(servant, {
        removed: studyYearScopes.map((scope) => scope.permission_id as string),
        added: [{ adminOnService }],
      }),
      null,
    );
    assert.deepEqual(await loadServantScopeStudyYears(servant), [null]);
  });

  it("can hold a whole service next to a study year of another one", async () => {
    const servant = await seedHumanUser();
    const [wholeService, otherService] = [await seedService(), await seedService()];

    assert.equal(
      await saveScopesAsTheAppDoes(servant, {
        added: [
          { adminOnService: wholeService },
          { adminOnService: otherService, serviceStudyYear: 5 },
        ],
      }),
      null,
    );
  });
});
