import assert from "node:assert/strict";
import { beforeEach, describe, it } from "vitest";
import { exportData } from "../../src/export/export_data";
import { seedCallerHolding } from "../support/account_seeds";
import { answerToApp, errorAnswer } from "../support/callables";
import { FakeFirebaseAuth, FakeStorage } from "../support/fake_firebase";
import { HasuraFault, whileHasuraFails } from "../support/faulty_hasura";
import { seedService } from "../support/local_hasura";

const MAY_NOT_EXPORT = errorAnswer(
  "PERMISSION_DENIED",
  "User does not have permission to export requested data",
);

describe("exportData", () => {
  let firebaseAuth: FakeFirebaseAuth;

  beforeEach(() => {
    firebaseAuth = new FakeFirebaseAuth();
    new FakeStorage();
  });

  async function signedInCallerHolding(...permissions: string[]) {
    const caller = await seedCallerHolding(...permissions);
    firebaseAuth.seedAccount({ uid: caller.authId });

    return caller;
  }

  function signedInExporter() {
    return signedInCallerHolding("approved", "readAllData", "exportData", "exportAllData");
  }

  it("answers the address of the workbook to a caller who may export", async () => {
    const exporter = await signedInExporter();

    const answer = await answerToApp(exportData, { servicesIds: [await seedService()] }, exporter);

    const { downloadUrl } = (answer as { result: { downloadUrl: string } }).result;
    assert.match(downloadUrl, new RegExp(`^signed-read:exports/${exporter.uid}/.+\\.xlsx$`));
  });

  it("refuses a caller who may not export what is asked", async () => {
    const reader = await signedInCallerHolding("approved", "readAllData");

    assert.deepEqual(
      await answerToApp(exportData, { servicesIds: [await seedService()] }, reader),
      MAY_NOT_EXPORT,
    );
  });

  it("answers which step failed when Hasura fails", async () => {
    const exporter = await signedInExporter();
    const request = { servicesIds: [await seedService()] };
    const answerWhile = (operation: string, fault: HasuraFault) =>
      whileHasuraFails({ [operation]: fault }, () => answerToApp(exportData, request, exporter));

    for (const fault of ["refused", "answered without data"] as const) {
      assert.deepEqual(await answerWhile("authorizeExportRequest", fault), MAY_NOT_EXPORT);
      assert.deepEqual(
        await answerWhile("exportData", fault),
        errorAnswer("INTERNAL", "Failed to fetch export data"),
      );
    }
    assert.deepEqual(
      await answerWhile("authorizeExportRequest", "unreachable"),
      errorAnswer("INTERNAL", "INTERNAL"),
    );
    assert.deepEqual(await answerWhile("exportData", "unreachable"), errorAnswer("INTERNAL", "INTERNAL"));
  });
});
