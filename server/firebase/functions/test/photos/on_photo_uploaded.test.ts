import { storageBucket } from "firebase-functions/params";
import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { beforeEach, describe, it } from "vitest";
import * as sharp from "sharp";
import { onPhotoUploaded } from "../../src/photos/on_photo_uploaded";
import { FakeStorage } from "../support/fake_firebase";
import { whileHasuraIsUnreachable, whileHasuraRefusesEverything } from "../support/faulty_hasura";
import { runSql, seedFamily, seedHumanUser, seedPerson } from "../support/local_hasura";

const BLURHASH_OF_FIVE_BY_FIVE_COMPONENTS = /^e.{53}$/;
const UPLOADED_AT = "2026-12-24T10:00:00.000Z";

describe("onPhotoUploaded", () => {
  let storage: FakeStorage;

  beforeEach(() => {
    storage = new FakeStorage();
  });

  async function upload(path: string): Promise<void> {
    storage.put(path, await redSquare());
    await (onPhotoUploaded.run as (event: unknown) => unknown)({
      data: { id: `${storageBucket.value()}/${path}/1`, name: path, updated: UPLOADED_AT },
    });
  }

  it("stores when the photo of a person was uploaded and its blurhash", async () => {
    const personId = await seedPerson({ familyId: await seedFamily() });

    await upload(`persons/${personId}`);

    const [[time, blurhash]] = await runSql(
      `select to_char(photo_updated_at at time zone 'utc', 'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'), blurhash
       from public.persons where id = '${personId}';`,
    );
    assert.equal(time, UPLOADED_AT);
    assert.match(blurhash, BLURHASH_OF_FIVE_BY_FIVE_COMPONENTS);
  });

  it("stores the photo of a user on the user", async () => {
    const uid = await seedHumanUser();

    await upload(`users/${uid}`);

    const [[blurhash]] = await runSql(`select blurhash from auth.users_data where uid = '${uid}';`);
    assert.match(blurhash, BLURHASH_OF_FIVE_BY_FIVE_COMPONENTS);
  });

  it("ignores a file that is no photo", async () => {
    await upload(`exports/${randomUUID()}`);
  });

  it("fails the event when nothing holds the photo or Hasura fails", async () => {
    const personId = await seedPerson({ familyId: await seedFamily() });

    await assert.rejects(upload(`persons/${randomUUID()}`));
    await assert.rejects(whileHasuraIsUnreachable(() => upload(`persons/${personId}`)));
    await assert.rejects(whileHasuraRefusesEverything(() => upload(`persons/${personId}`)));
  });
});

function redSquare(): Promise<Buffer> {
  return sharp.default({ create: { width: 8, height: 8, channels: 3, background: "red" } }).png().toBuffer();
}
