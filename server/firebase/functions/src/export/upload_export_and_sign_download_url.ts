import { getStorage } from "firebase-admin/storage";
import { storageBucket } from "firebase-functions/params";

const TEN_MINUTES_MS = 1000 * 60 * 10;

export async function uploadExportAndSignDownloadUrl({
  hasuraUID,
  pathInUserFolder,
  content,
}: {
  hasuraUID: string;
  pathInUserFolder: string;
  content: Buffer;
}): Promise<string> {
  const file = getStorage()
    .bucket(storageBucket.value())
    .file(`exports/${hasuraUID}/${pathInUserFolder}`);
  await file.save(content, {
    metadata: {
      contentType:
        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
    },
  });

  const [downloadUrl] = await file.getSignedUrl({
    version: "v4",
    action: "read",
    expires: Date.now() + TEN_MINUTES_MS,
  });

  return downloadUrl;
}
