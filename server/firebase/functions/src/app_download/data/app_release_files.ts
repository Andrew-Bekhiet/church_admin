import type { GetFilesOptions } from "@google-cloud/storage";
import { getStorage } from "firebase-admin/storage";
import { appReleaseBucketName } from "../../platform/secrets";
import { AppRelease, AppReleaseFile } from "../domain/app_release";

const SIGNED_URL_LIFETIME_MS = 1000 * 60 * 20;

const CONTENT_TYPE_OF_EXTENSION: Record<string, string> = {
  apk: "application/vnd.android.package-archive",
  ipa: "application/octet-stream",
};

export async function listAppReleaseFiles(): Promise<AppReleaseFile[]> {
  const releaseFiles: AppReleaseFile[] = [];
  let pageToken: string | undefined;

  do {
    const [files, nextQuery] = await releaseBucket().getFiles({ prefix: "app-release-v", pageToken });

    releaseFiles.push(...files.map(({ name, metadata: { size, contentType } }) => ({
      name,
      size: size?.toString(),
      contentType,
    })));
    pageToken = (nextQuery as GetFilesOptions | undefined)?.pageToken;
  } while (pageToken);

  return releaseFiles;
}

export async function signAppReleaseUrl({ version, extension, file }: AppRelease): Promise<string> {
  const [url] = await releaseBucket()
    .file(`app-release-v${version}.${extension}`)
    .getSignedUrl({
      queryParams: {
        "content-length": file.size ?? "",
        "response-content-type": file.contentType ?? CONTENT_TYPE_OF_EXTENSION[extension],
      },
      expires: Date.now() + SIGNED_URL_LIFETIME_MS,
      version: "v4",
      action: "read",
      promptSaveAs: `church-admin-v${version}.${extension}`,
    });

  return url;
}

function releaseBucket() {
  return getStorage().bucket(appReleaseBucketName.value());
}
