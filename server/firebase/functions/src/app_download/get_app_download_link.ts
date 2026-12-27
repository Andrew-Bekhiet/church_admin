import { https } from "firebase-functions/v2";
import { assertUserAuthenticatedAndApproved } from "../platform/callables/assert_caller";
import { newestAppDownloadLink } from "./application/newest_app_download_link";
import { isAppPlatform } from "./domain/app_release";

export const getAppDownloadLink = https.onCall({}, async (request) => {
  const { authUser } = await assertUserAuthenticatedAndApproved(request.auth);
  const platform = request.data.platform ?? "android";

  if (!isAppPlatform(platform)) {
    console.error("Invalid platform", platform);
    throw new https.HttpsError("invalid-argument", "invalid platform");
  }

  console.log("Generating download link for user", authUser.uid, "platform", platform);

  return newestAppDownloadLink(platform);
});
