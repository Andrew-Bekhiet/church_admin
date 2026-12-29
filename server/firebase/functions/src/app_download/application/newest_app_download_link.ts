import { listAppReleaseFiles, signAppReleaseUrl } from "../data/app_release_files";
import { AppPlatform, newestReleaseFor } from "../domain/app_release";

export async function newestAppDownloadLink(platform: AppPlatform): Promise<string> {
  const release = newestReleaseFor(platform, await listAppReleaseFiles());

  if (!release) throw new Error(`No release of the app for ${platform}`);

  console.log("Newest release", platform, release.version);

  return signAppReleaseUrl(release);
}
