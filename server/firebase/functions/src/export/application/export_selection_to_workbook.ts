import { HasuraRefusal } from "../../platform/hasura/hasura_data_or_throw";
import { Refusal } from "../../platform/pure/refusal";
import { saveWorkbookAndSignItsUrl } from "../data/export_files";
import { getExportPayloadAsUser, getExportPermissions } from "../data/export_queries";
import { ExportPermission, exportableKindsOf } from "../domain/export_permission";
import { ExportSelection } from "../domain/export_selection";
import { ExportPayload, buildWorkbookBuffer } from "../domain/to_excel";

export async function exportSelectionToWorkbook(
  uid: string,
  selection: ExportSelection,
): Promise<{ downloadUrl: string }> {
  await assertUserMayExport(uid, selection);

  const exportId = new Date().toISOString();
  const workbook = buildWorkbookBuffer(await getExportPayloadOrRefusal(uid, selection));

  return { downloadUrl: await saveWorkbookAndSignItsUrl({ uid, exportId, workbook }) };
}

async function assertUserMayExport(uid: string, selection: ExportSelection): Promise<void> {
  const exportableKinds = exportableKindsOf(
    selection,
    await getExportPermissionsOrNoneWhenRefused(uid, selection),
  );

  if (Object.values(exportableKinds).every(Boolean)) return;

  console.error("User does not have permission to export requested data", exportableKinds);
  throw new Refusal("permission-denied", "User does not have permission to export requested data");
}

async function getExportPermissionsOrNoneWhenRefused(
  uid: string,
  selection: ExportSelection,
): Promise<ExportPermission[]> {
  try {
    return await getExportPermissions(uid, selection);
  } catch (e) {
    if (!(e instanceof HasuraRefusal)) throw e;

    console.error("Failed to authorize the export", e);

    return [];
  }
}

async function getExportPayloadOrRefusal(
  uid: string,
  selection: ExportSelection,
): Promise<ExportPayload> {
  try {
    return await getExportPayloadAsUser(uid, selection);
  } catch (e) {
    if (!(e instanceof HasuraRefusal)) throw e;

    console.error("Failed to fetch export data", e);
    throw new Refusal("internal", "Failed to fetch export data");
  }
}
