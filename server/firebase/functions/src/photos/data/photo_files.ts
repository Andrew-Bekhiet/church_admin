import { getStorage } from "firebase-admin/storage";
import { storageBucket } from "firebase-functions/params";

const SIGNED_URL_LIFETIME_MS = 1000 * 60 * 5;

export async function deletePhotoFile(path: string): Promise<void> {
  await fileAt(path).delete();
}

export async function downloadPhotoFile(path: string): Promise<Buffer> {
  const [content] = await fileAt(path).download();

  return content;
}

export async function signPhotoUrl(
  { action, path, contentType }: { action: "read" | "write"; path: string; contentType?: string },
): Promise<string> {
  const [url] = await fileAt(path).getSignedUrl({
    expires: Date.now() + SIGNED_URL_LIFETIME_MS,
    version: "v4",
    action,
    contentType,
  });

  return url;
}

function fileAt(path: string) {
  return getStorage().bucket(storageBucket.value()).file(path);
}
