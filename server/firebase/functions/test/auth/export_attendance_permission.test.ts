import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { describe, it } from "node:test";
import { isAxiosError } from "axios";
import {
  AdminOnEntry,
  AdminOnInput,
  assertCallerManagesScopes,
} from "../../src/auth/caller_manages_scopes";
import {
  AdminOnFixture,
  rowsWhere,
  rowWhere,
  seedServantAssignment,
} from "../support/khen_etfi_seeds";
import {
  graphqlAs,
  runSql,
  seedGroup,
  seedHumanUser,
  seedHumanUserHolding,
  seedService,
} from "../support/local_hasura";

async function seedContainers(): Promise<{ serviceId: string; groupId: string }> {
  const serviceId = await seedService();

  return { serviceId, groupId: await seedGroup(serviceId) };
}

async function seedManagerOfAllUsers(...extraPermissions: string[]): Promise<string> {
  const uid = await seedHumanUser();
  const permissions = ["readAllData", "writeAllData", "manageAllUsers", ...extraPermissions];

  await runSql(
    `insert into auth.users_permissions (uid, permission) values
     ${permissions.map((permission) => `('${uid}', '${permission}')`).join(", ")};`,
  );

  return uid;
}

function grantAttendanceExportInDatabaseAs(granter: string, uid: string, adminOn: AdminOnFixture) {
  const [container, flag, id] = "groupId" in adminOn
    ? ["admin_on_group", "group_allow_export_attendance", adminOn.groupId]
    : ["admin_on_service", "service_allow_export_attendance", (adminOn as { serviceId: string }).serviceId];

  return runSql(
    `select set_config('hasura.user', '{"x-hasura-user-id": "${granter}"}', true);
     insert into auth.users_admin_on (uid, ${container}, ${flag}) values ('${uid}', '${id}', true);`,
  );
}

function isRefusedBecause(reason: RegExp) {
  return (error: unknown) =>
    isAxiosError(error) && reason.test(JSON.stringify(error.response?.data));
}

async function errorsOfMutationAs(uid: string, mutation: string, object: object) {
  const { errors } = await graphqlAs("user", mutation, { object }, uid);

  return errors?.map(({ message }) => message).join() ?? null;
}

function giveChurchWideAttendanceExportAs(manager: string, servant: string) {
  return errorsOfMutationAs(
    manager,
    `mutation($object: AuthUsersPermissionsInsertInput!) {
      insertAuthUsersPermissions(objects: [$object]) { affectedRows }
    }`,
    { uid: servant, permission: "exportAllAttendance" },
  );
}

async function holdsChurchWideAttendanceExport(uid: string): Promise<boolean> {
  const grants = await rowsWhere(
    "auth.users_permissions",
    `uid = '${uid}' and permission = 'exportAllAttendance'`,
  );

  return grants.length === 1;
}

describe("the permission to export attendance", () => {
  for (const container of ["service", "group"] as const) {
    const adminOnIn = async (): Promise<AdminOnFixture> => {
      const { serviceId, groupId } = await seedContainers();

      return container === "service" ? { serviceId } : { groupId };
    };

    it(`cannot be given on a ${container} by a manager who lacks it there`, async () => {
      const adminOn = await adminOnIn();
      const manager = await seedHumanUser();
      await seedServantAssignment(manager, adminOn, {
        allowEdit: true, allowExport: true, adminOnUsers: true,
      });

      await assert.rejects(
        grantAttendanceExportInDatabaseAs(manager, await seedHumanUser(), adminOn),
        isRefusedBecause(/beyond your own authority/),
      );
    });

    it(`can be given on a ${container} by a manager who has it there`, async () => {
      const adminOn = await adminOnIn();
      const [manager, servant] = [await seedHumanUser(), await seedHumanUser()];
      await seedServantAssignment(manager, adminOn, {
        allowEdit: true, adminOnUsers: true, allowExportAttendance: true,
      });

      await grantAttendanceExportInDatabaseAs(manager, servant, adminOn);

      const scope = await rowWhere("auth.users_admin_on", `uid = '${servant}'`);
      assert.ok(scope.service_allow_export_attendance || scope.group_allow_export_attendance);
    });
  }

  it("can be given on any service or group by a manager of all users", async () => {
    const { serviceId, groupId } = await seedContainers();
    const [manager, servant] = [await seedManagerOfAllUsers(), await seedHumanUser()];

    for (const scope of [
      { adminOnService: serviceId, serviceAllowExportAttendance: true },
      { adminOnGroup: groupId, groupAllowExportAttendance: true },
    ]) {
      assert.equal(
        await errorsOfMutationAs(
          manager,
          `mutation($object: AuthUsersAdminOnInsertInput!) {
            insertAuthUsersAdminOn(objects: [$object]) {
              returning { serviceAllowExportAttendance groupAllowExportAttendance }
            }
          }`,
          { uid: servant, ...scope },
        ),
        null,
      );
    }
  });

  it("over the whole church can only be given by a manager who has it", async () => {
    for (const [manager, isGiven] of [
      [await seedManagerOfAllUsers(), false],
      [await seedManagerOfAllUsers("exportAllAttendance"), true],
    ] as const) {
      const servant = await seedHumanUser();

      await giveChurchWideAttendanceExportAs(manager, servant);

      assert.equal(await holdsChurchWideAttendanceExport(servant), isGiven);
    }
  });

  for (const [managersPermission, isGiven] of [
    ["exportAllAttendance", true],
    ["readAllData", false],
  ] as const) {
    it(`over the whole church ${isGiven ? "can" : "cannot"} be given by a manager of one service who holds ${managersPermission}`, async () => {
      const serviceId = await seedService();
      const [manager, servant] = [
        await seedHumanUserHolding(managersPermission),
        await seedHumanUser(),
      ];
      await seedServantAssignment(manager, { serviceId }, { allowEdit: true, adminOnUsers: true });
      await seedServantAssignment(servant, { serviceId });

      await giveChurchWideAttendanceExportAs(manager, servant);

      assert.equal(await holdsChurchWideAttendanceExport(servant), isGiven);
    });
  }

  it("does not exist on an area", async () => {
    const areaId = randomUUID();
    const uid = await seedHumanUser();
    await runSql(`insert into public.areas (id, name) values ('${areaId}', 'area ${areaId}');`);

    await assert.rejects(
      runSql(
        `insert into auth.users_admin_on (uid, admin_on_area, service_allow_export_attendance)
         values ('${uid}', '${areaId}', true);`,
      ),
      isRefusedBecause(/users_admin_on_service_export_attendance_needs_service_check/),
    );
  });

  describe("in a new account's scopes", () => {
    const serviceId = randomUUID();
    const managedScope: AdminOnEntry = { adminOnService: serviceId, serviceAdminOnUsers: true };
    const requestedScope = AdminOnInput.parse({
      adminOnService: serviceId,
      serviceAllowExportAttendance: true,
    });

    it("is refused when the caller lacks it, whatever else he may export", () => {
      assert.throws(
        () =>
          assertCallerManagesScopes(
            [{ ...managedScope, serviceAllowExport: true }],
            [requestedScope],
          ),
        { code: "permission-denied" },
      );
    });

    it("is accepted when the caller has it", () => {
      assert.doesNotThrow(() =>
        assertCallerManagesScopes(
          [{ ...managedScope, serviceAllowExportAttendance: true }],
          [requestedScope],
        )
      );
    });
  });
});
