import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";
import * as XLSX from "xlsx";
import { buildWorkbookBuffer, type ExportPayload } from "../../src/export/to_excel";
import { graphqlAs } from "./local_hasura";

export async function exportSheetRowsAsAdmin(
  sheet: "persons" | "families" | "stores",
  id: string,
): Promise<Record<string, unknown>[]> {
  const query = fs.readFileSync(
    path.join(process.cwd(), "src/export/export_data.graphql"),
    "utf8",
  );
  const matchNoPersons = { id: { _isNull: true } };
  const response = await graphqlAs("admin", query, {
    personsWhere: sheet === "persons" ? { id: { _eq: id } } : matchNoPersons,
    familiesWhere: { id: { _eq: id } },
    storesWhere: { id: { _eq: id } },
    includeFamilies: sheet === "families",
    includeStores: sheet === "stores",
    includeStreets: false,
    includeAreas: false,
    includeClasses: false,
    includeGroups: false,
    includeServices: false,
  });

  assert.equal(response.errors, undefined);

  const workbook = XLSX.read(
    buildWorkbookBuffer({ [sheet]: response.data![sheet] } as ExportPayload),
  );

  return XLSX.utils.sheet_to_json(workbook.Sheets[sheet]!);
}
