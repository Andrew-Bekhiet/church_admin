import { https } from "firebase-functions/v2";
import { deleteAccountAndKeepItsUser } from "./application/delete_account_and_keep_its_user";

export const deleteMyAccount = https.onCall(async ({ auth }) => {
  const authId = auth?.uid;

  if (!authId) {
    throw new https.HttpsError("unauthenticated", "User not authenticated");
  }

  try {
    await deleteAccountAndKeepItsUser(authId);
  } catch (e) {
    console.error("Error deleting user:", e);
    throw new https.HttpsError("internal", "Error deleting user");
  }

  console.log(`User ${authId} deleted successfully`);

  return { success: true };
});
