import { https } from "firebase-functions/v2";
import { DateTime } from "luxon";
import { randomUUID } from "node:crypto";
import { assertUserAuthenticatedAndApproved } from "../common";
import { uploadExportAndSignDownloadUrl } from "../export/upload_export_and_sign_download_url";
import { createAttendanceExportAsUser } from "./application/create_attendance_export_as_user";
import { AttendanceExportRequestSchema } from "./domain/attendance_export_request";

export const exportAttendance = https.onCall(
  { memory: "2GiB", timeoutSeconds: 180, concurrency: 1, maxInstances: 3 },
  async ({ auth, data }) => {
    await assertUserAuthenticatedAndApproved(auth);

    const hasuraUID = auth?.token["x-hasura-user-id"];
    if (!hasuraUID) {
      throw new https.HttpsError("unauthenticated", "unauthenticated");
    }

    const request = AttendanceExportRequestSchema.safeParse(data);
    if (!request.success) {
      throw new https.HttpsError(
        "invalid-argument",
        "Invalid request data",
        request.error.issues,
      );
    }

    const { fileName, content } = await createAttendanceExportAsUser(
      hasuraUID,
      request.data,
      DateTime.now(),
    );

    return {
      downloadUrl: await uploadExportAndSignDownloadUrl({
        hasuraUID,
        pathInUserFolder: `${randomUUID()}/${fileName}`,
        content,
      }),
    };
  },
);
