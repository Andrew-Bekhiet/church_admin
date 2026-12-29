import { https } from "firebase-functions/v2";
import { answeringRefusals } from "../platform/callables/answering_refusals";
import { assertUserAuthenticatedAndApproved } from "../platform/callables/assert_caller";
import { exportSelectionToWorkbook } from "./application/export_selection_to_workbook";
import { exportSelection } from "./domain/export_selection";

export const exportData = https.onCall({ memory: "512MiB" }, answeringRefusals(async ({ auth, data }) => {
  await assertUserAuthenticatedAndApproved(auth);

  const uid = auth?.token["x-hasura-user-id"];
  if (!uid) throw new https.HttpsError("unauthenticated", "unauthenticated");

  const requestedSelection = exportSelection.safeParse(data);
  if (!requestedSelection.success) {
    throw new https.HttpsError(
      "invalid-argument",
      "Invalid request data",
      requestedSelection.error.issues,
    );
  }

  return exportSelectionToWorkbook(uid, requestedSelection.data);
}));
