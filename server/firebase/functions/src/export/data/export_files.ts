import { getStorage } from "firebase-admin/storage";
import { storageBucket } from "firebase-functions/params";

const SIGNED_URL_LIFETIME_MS = 1000 * 60 * 10;
const XLSX_CONTENT_TYPE = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";

export async function saveWorkbookAndSignItsUrl(
  { uid, exportId, workbook }: { uid: string; exportId: string; workbook: Buffer },
): Promise<string> {
  const file = getStorage().bucket(storageBucket.value()).file(`exports/${uid}/${exportId}.xlsx`);

  await file.save(workbook, { metadata: { contentType: XLSX_CONTENT_TYPE } });

  const [url] = await file.getSignedUrl({
    version: "v4",
    action: "read",
    expires: Date.now() + SIGNED_URL_LIFETIME_MS,
  });

  return url;
}
