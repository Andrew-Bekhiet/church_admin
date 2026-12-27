import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { beforeEach, describe, it } from "vitest";
import { deletePhoto } from "../../src/photos/delete_photo";
import { getDownloadUrl } from "../../src/photos/get_download_url";
import { getUploadUrl } from "../../src/photos/get_upload_url";
import { seedCallerHolding } from "../support/account_seeds";
import { answerToApp, Caller, errorAnswer } from "../support/callables";
import { FakeFirebaseAuth, FakeStorage } from "../support/fake_firebase";
import {
  HASURA_REFUSAL,
  whileHasuraFails,
  whileHasuraIsUnreachable,
  whileHasuraRefusesEverything,
} from "../support/faulty_hasura";
import { runSql, seedFamily, seedPerson } from "../support/local_hasura";

const UNAUTHENTICATED = errorAnswer("UNAUTHENTICATED", "unauthenticated");

function notFoundIn(table: string, id: string) {
  return errorAnswer("NOT_FOUND", `Object with id ${id} in table ${table} was not found`);
}

describe("the photo callables", () => {
  let firebaseAuth: FakeFirebaseAuth;
  let storage: FakeStorage;

  beforeEach(() => {
    firebaseAuth = new FakeFirebaseAuth();
    storage = new FakeStorage();
  });

  async function signedInCallerHolding(...permissions: string[]) {
    const caller = await seedCallerHolding(...permissions);
    firebaseAuth.seedAccount({ uid: caller.authId });

    return caller;
  }

  function signedInEditor() {
    return signedInCallerHolding("approved", "readAllData", "writeAllData");
  }

  describe("getDownloadUrl", () => {
    it("signs a photo the caller may see", async () => {
      const reader = await signedInCallerHolding("approved", "readAllData");
      const personId = await seedPerson({ familyId: await seedFamily() });

      assert.deepEqual(
        await answerToApp(getDownloadUrl, { table: "persons", id: personId }, reader),
        { result: `signed-read:persons/${personId}` },
      );
    });

    it("answers not-found to a photo the caller may not see", async () => {
      const caller = await signedInCallerHolding("approved");
      const personId = await seedPerson({ familyId: await seedFamily() });

      assert.deepEqual(
        await answerToApp(getDownloadUrl, { table: "persons", id: personId }, caller),
        notFoundIn("persons", personId),
      );
    });

    it("signs a public photo for every approved user", async () => {
      const caller = await signedInCallerHolding("approved");
      const areaId = await seedArea();

      assert.deepEqual(
        await answerToApp(getDownloadUrl, { table: "areas", id: areaId }, caller),
        { result: `signed-read:areas/${areaId}` },
      );
    });

    it("signs the photo of the person linked to a user", async () => {
      const caller = await signedInCallerHolding("approved");
      const personId = await seedPerson({ familyId: await seedFamily() });
      await runSql(`update public.persons set uid = '${caller.uid}' where id = '${personId}';`);

      assert.deepEqual(
        await answerToApp(getDownloadUrl, { table: "users", id: caller.uid }, caller),
        { result: `signed-read:persons/${personId}` },
      );
    });

    it("answers not-found for a user without a person, and when Hasura fails to say", async () => {
      const caller = await signedInCallerHolding("approved");
      const noPerson = errorAnswer("NOT_FOUND", `User with id ${caller.uid} has no linked person`);
      const read = () => answerToApp(getDownloadUrl, { table: "users", id: caller.uid }, caller);

      assert.deepEqual(await read(), noPerson);
      assert.deepEqual(await whileHasuraFails({ getPersonIdFromUser: "unreachable" }, read), noPerson);
      assert.deepEqual(await whileHasuraFails({ getPersonIdFromUser: "refused" }, read), noPerson);
    });

    it("answers not-found to an id that is no uuid, except in a public table", async () => {
      const reader = await signedInCallerHolding("approved", "readAllData");

      assert.deepEqual(
        await answerToApp(getDownloadUrl, { table: "families", id: "not-a-uuid" }, reader),
        notFoundIn("families", "not-a-uuid"),
      );
      assert.deepEqual(
        await answerToApp(getDownloadUrl, { table: "streets", id: "not-a-uuid" }, reader),
        { result: "signed-read:streets/not-a-uuid" },
      );
    });

    it("hides a private photo and still signs a public one when Hasura fails to say what the caller may see", async () => {
      const reader = await signedInCallerHolding("approved", "readAllData");
      const [personId, areaId] = [await seedPerson({ familyId: await seedFamily() }), await seedArea()];

      for (const fault of ["unreachable", "refused"] as const) {
        await whileHasuraFails({ checkPermissions: fault }, async () => {
          assert.deepEqual(
            await answerToApp(getDownloadUrl, { table: "persons", id: personId }, reader),
            notFoundIn("persons", personId),
          );
          assert.deepEqual(
            await answerToApp(getDownloadUrl, { table: "areas", id: areaId }, reader),
            { result: `signed-read:areas/${areaId}` },
          );
        });
      }
    });

    it("treats an account Church Admin does not link to the caller's user as one that sees public photos only", async () => {
      const { uid } = await seedCallerHolding("approved", "readAllData");
      const { uid: unlinkedAuthId } = firebaseAuth.seedAccount();
      const caller: Caller = { authId: unlinkedAuthId, uid };
      const [personId, areaId] = [await seedPerson({ familyId: await seedFamily() }), await seedArea()];

      assert.deepEqual(
        await answerToApp(getDownloadUrl, { table: "persons", id: personId }, caller),
        notFoundIn("persons", personId),
      );
      assert.deepEqual(
        await answerToApp(getDownloadUrl, { table: "areas", id: areaId }, caller),
        { result: `signed-read:areas/${areaId}` },
      );
    });

    it("answers unauthenticated to a caller who is not approved, and when Hasura fails to say", async () => {
      const [approved, pending] = [await signedInCallerHolding("approved"), await signedInCallerHolding()];
      const { uid: strangerAuthId } = firebaseAuth.seedAccount();
      const areaId = await seedArea();
      const readAs = (caller?: Caller) => answerToApp(getDownloadUrl, { table: "areas", id: areaId }, caller);

      assert.deepEqual(await readAs(pending), UNAUTHENTICATED);
      assert.deepEqual(await readAs({ authId: strangerAuthId }), UNAUTHENTICATED);
      assert.deepEqual(await readAs({ authId: strangerAuthId, uid: randomUUID() }), UNAUTHENTICATED);
      assert.deepEqual(await readAs(undefined), UNAUTHENTICATED);
      assert.deepEqual(await whileHasuraIsUnreachable(() => readAs(approved)), UNAUTHENTICATED);
      assert.deepEqual(await whileHasuraRefusesEverything(() => readAs(approved)), UNAUTHENTICATED);
    });
  });

  it("says what is wrong with a request, after checking who sends it", async () => {
    const editor = await signedInEditor();
    const id = randomUUID();
    const wrongRequests: [unknown, string][] = [
      [{}, "'table' and 'id' parameters must be supplied"],
      [{ table: "areas" }, "'table' and 'id' parameters must be supplied"],
      [{ id, contentType: 1 }, "'table' and 'id' parameters must be supplied"],
      [{ table: 1, id: 1 }, "'table' must be string"],
      [{ table: "secrets", id: 1 }, "'id' must be string"],
      [
        { table: "secrets", id },
        "'table' must be one of " +
        "[\"areas\",\"streets\",\"services\",\"users\",\"stores\",\"families\",\"groups\",\"classes\",\"persons\"]",
      ],
    ];
    const badContentType = { table: "secrets", id, contentType: 1 };

    for (const callable of [getDownloadUrl, getUploadUrl, deletePhoto]) {
      for (const [request, message] of wrongRequests) {
        assert.deepEqual(await answerToApp(callable, request, editor), errorAnswer("INVALID_ARGUMENT", message));
        assert.deepEqual(await answerToApp(callable, request), UNAUTHENTICATED);
      }
      assert.deepEqual(await answerToApp(callable, null, editor), errorAnswer("INTERNAL", "INTERNAL"));
    }
    for (const callable of [getDownloadUrl, getUploadUrl]) {
      assert.deepEqual(
        await answerToApp(callable, badContentType, editor),
        errorAnswer("INVALID_ARGUMENT", "'contentType' must be string"),
      );
    }
  });

  it("lets everyone change their own user's photo and nobody else's", async () => {
    const caller = await signedInCallerHolding("approved");
    const editor = await signedInEditor();
    const personId = await seedPerson({ familyId: await seedFamily() });
    await runSql(`update public.persons set uid = '${caller.uid}' where id = '${personId}';`);
    const photo = { table: "users", id: caller.uid, contentType: "image/png" };

    assert.deepEqual(
      await answerToApp(getUploadUrl, photo, caller),
      { result: `signed-write:persons/${personId}` },
    );
    assert.equal(storage.signedUrlRequests[0].contentType, "image/png");
    assert.deepEqual(await answerToApp(getUploadUrl, photo, editor), notFoundIn("users", caller.uid));
  });

  describe("getUploadUrl", () => {
    it("signs an upload for a caller who may edit and refuses one who may only read", async () => {
      const [editor, reader] = [
        await signedInEditor(),
        await signedInCallerHolding("approved", "readAllData"),
      ];
      const areaId = await seedArea();

      assert.deepEqual(
        await answerToApp(getUploadUrl, { table: "areas", id: areaId, contentType: "image/png" }, editor),
        { result: `signed-write:areas/${areaId}` },
      );
      assert.deepEqual(
        await answerToApp(getUploadUrl, { table: "areas", id: areaId }, reader),
        notFoundIn("areas", areaId),
      );
    });

    it("refuses the photo of a person linked to another user", async () => {
      const editor = await signedInEditor();
      const { uid: otherUid } = await seedCallerHolding("approved");
      const personId = await seedPerson({ familyId: await seedFamily() });
      await runSql(`update public.persons set uid = '${otherUid}' where id = '${personId}';`);

      assert.deepEqual(
        await answerToApp(getUploadUrl, { table: "persons", id: personId }, editor),
        errorAnswer("PERMISSION_DENIED", "You can only upload your own photo"),
      );
    });
  });

  describe("deletePhoto", () => {
    it("deletes the photo and clears its time", async () => {
      const editor = await signedInEditor();
      const areaId = await seedArea();

      assert.deepEqual(
        await answerToApp(deletePhoto, { table: "areas", id: areaId }, editor),
        { result: true },
      );
      assert.deepEqual(storage.deletedPaths, [`areas/${areaId}`]);
      assert.equal(await photoTimeOfArea(areaId), "NULL");
    });

    it("answers not-found with Hasura's reasons when Hasura refuses to clear the time", async () => {
      const editor = await signedInEditor();
      const areaId = await seedArea();

      assert.deepEqual(
        await whileHasuraFails(
          { updatePhotoTime: "refused" },
          () => answerToApp(deletePhoto, { table: "areas", id: areaId }, editor),
        ),
        {
          error: {
            status: "NOT_FOUND",
            message: `Object ${areaId} was not found in areas`,
            details: HASURA_REFUSAL,
          },
        },
      );
    });

    it("answers not-found when nothing holds the photo", async () => {
      const editor = await signedInEditor();
      const areaId = randomUUID();

      await whileHasuraFails({}, async () => {
        assert.deepEqual(
          await answerToApp(deletePhoto, { table: "areas", id: areaId }, editor),
          errorAnswer("NOT_FOUND", `Object ${areaId} was not found in areas`),
        );
      });
    });

    it("answers internal when Hasura cannot be reached to clear the time", async () => {
      const editor = await signedInEditor();
      const areaId = await seedArea();

      assert.deepEqual(
        await whileHasuraFails(
          { updatePhotoTime: "unreachable" },
          () => answerToApp(deletePhoto, { table: "areas", id: areaId }, editor),
        ),
        errorAnswer("INTERNAL", "INTERNAL"),
      );
    });
  });
});

async function seedArea(): Promise<string> {
  const areaId = randomUUID();

  await runSql(
    `insert into public.areas (id, name, photo_updated_at)
     values ('${areaId}', 'area ${areaId}', '2026-12-01T00:00:00Z');`,
  );

  return areaId;
}

async function photoTimeOfArea(areaId: string): Promise<string> {
  return (await runSql(`select photo_updated_at from public.areas where id = '${areaId}';`))[0][0];
}
